# Migrate Longhorn -> Rook Ceph

Runbook to move every PVC from StorageClass `longhorn` to `ceph-block`, then remove Longhorn.
Longhorn and Ceph run side by side during the migration; apps are moved one at a time.

## 0. Prerequisites (check before installing Rook)

- **Raw disks for Ceph.** Each OSD needs an empty disk or partition (no filesystem, no partition table).
  Ceph cannot use the disk Longhorn writes to (`/var/lib/longhorn` on the root disk).
  ```sh
  lsblk -f   # on every storage node: the OSD device must have an empty FSTYPE
  ```
  With `useAllDevices: true` Rook takes **every** empty disk it finds. Prefer listing nodes/devices explicitly
  (`useAllNodes: false`, `useAllDevices: false`, `nodes: [...]`, see NOTE.md).
- **Node count.** `ceph-blockpool` uses `replicated.size: 3` with `failureDomain: host`, so it needs 3 nodes with OSDs.
  With fewer nodes, lower `size` (and `mon.count`, or set `mon.allowMultiplePerNode: true`).
- **Capacity.** Longhorn currently keeps 1 replica (`defaultReplicaCount: 1`). Ceph with `size: 3` uses 3x the raw space.
  Free raw Ceph capacity must be >= 3 x (sum of PVC sizes) + ~30% headroom (Ceph stops writes at 95% full).
- **Kernel module** `rbd` loaded on every node: `modprobe rbd`.
- **Backup.** Take a Longhorn backup/snapshot of every volume before starting.

## 1. Install Rook next to Longhorn

Follow [NOTE.md](NOTE.md). Keep `ceph-block` **non-default** while Longhorn is still the default
(`cephBlockPools[0].storageClass.isDefault: false` in `rook-ceph-cluster/values-prod.yaml`): two default
StorageClasses make new PVCs without `storageClassName` pick one unpredictably.

```sh
kubectl -n rook-system exec deploy/rook-ceph-tools -- ceph status   # HEALTH_OK
kubectl get sc                                                     # longhorn (default), ceph-block
```

Run the test PVC from NOTE.md before moving any data.

## 2. Inventory

```sh
kubectl get pvc -A -o custom-columns=NS:.metadata.namespace,NAME:.metadata.name,SC:.spec.storageClassName,SIZE:.spec.resources.requests.storage,OWNER:.metadata.labels
kubectl get pv -o custom-columns=PV:.metadata.name,SC:.spec.storageClassName,CLAIM:.spec.claimRef.name,NS:.spec.claimRef.namespace
```

Apps in this repo that use Longhorn (explicitly, or through the default StorageClass):

| App | Values file | Field | Migration method |
| --- | --- | --- | --- |
| Prometheus | `monitoring/kube-prometheus-stack/values-prod.yaml` | `prometheus.prometheusSpec.storageSpec...storageClassName: longhorn` | Recreate (metrics can be dropped) or copy |
| Loki | `loki/values-prod.yaml` | `singleBinary.persistence.storageClass: longhorn` | Recreate or copy |
| Redis | `redis/helm/values-prod.yaml` | `master/replica.persistence.storageClass: "longhorn"` | Copy (3.) |
| OpenSearch | `opensearch-system/opensearch/values-prod.yaml` | `persistence.storageClass: "longhorn"` | Copy (3.) or snapshot/restore |
| Vault | `vault-system/vault/values-prod.yaml` | `server.dataStorage/auditStorage.storageClass: "longhorn"` | Copy (3.) |
| Kafka (Strimzi) | `kafka-cluster/values.yaml` | `storage ... class: longhorn` | New node pool (4.) |
| CloudNativePG | `postgres/helm/postgres-cluster/cluster/values-prod.yaml` | `cluster.storage.storageClass: ""` (default SC) | Replace instances (5.) |
| Airflow | `airflow/helm/values-prod.yaml` | `storageClassName:` empty (default SC) | Recreate (logs/worker cache) |

Suggested order: low-risk first (Prometheus, Loki), then Redis, OpenSearch, Vault, Kafka, Postgres.

## 3. Generic method: copy a PVC (StatefulSet / Deployment)

`volumeClaimTemplates` in a StatefulSet is immutable, and a PVC cannot change StorageClass.
The PVC must keep its name (`data-<sts>-<n>`) so the StatefulSet picks it up again.
Steps below copy the data once and rebind the new PV to the original PVC name.

Variables:

```sh
NS=redis
STS=redis-master
OLD=redis-data-redis-master-0     # existing Longhorn PVC
TMP=$OLD-ceph                     # temporary Ceph PVC
SIZE=$(kubectl -n $NS get pvc $OLD -o jsonpath='{.spec.resources.requests.storage}')
```

1. **Stop the app** (no writes during the copy):
   ```sh
   kubectl -n $NS scale sts $STS --replicas=0
   ```

2. **Create the Ceph PVC and copy the data**:
   ```sh
   kubectl -n $NS apply -f - <<EOF
   apiVersion: v1
   kind: PersistentVolumeClaim
   metadata: { name: $TMP }
   spec:
     accessModes: [ReadWriteOnce]
     storageClassName: ceph-block
     resources: { requests: { storage: $SIZE } }
   EOF

   kubectl -n $NS apply -f - <<EOF
   apiVersion: batch/v1
   kind: Job
   metadata: { name: migrate-$OLD }
   spec:
     backoffLimit: 0
     template:
       spec:
         restartPolicy: Never
         containers:
           - name: rsync
             image: docker.io/instrumentisto/rsync-ssh:latest
             command: ["sh", "-c", "rsync -aHAX --numeric-ids --info=progress2 /src/ /dst/ && sync"]
             volumeMounts:
               - { name: src, mountPath: /src, readOnly: true }
               - { name: dst, mountPath: /dst }
         volumes:
           - name: src
             persistentVolumeClaim: { claimName: $OLD, readOnly: true }
           - name: dst
             persistentVolumeClaim: { claimName: $TMP }
   EOF
   kubectl -n $NS wait --for=condition=complete job/migrate-$OLD --timeout=2h
   kubectl -n $NS logs job/migrate-$OLD | tail
   kubectl -n $NS delete job migrate-$OLD
   ```
   Alternative tool: [pv-migrate](https://github.com/utkuozdemir/pv-migrate) (`pv-migrate --source $OLD --dest $TMP ...`).

3. **Keep both PVs** (do not let a PVC delete remove data):
   ```sh
   OLD_PV=$(kubectl -n $NS get pvc $OLD -o jsonpath='{.spec.volumeName}')
   NEW_PV=$(kubectl -n $NS get pvc $TMP -o jsonpath='{.spec.volumeName}')
   kubectl patch pv $OLD_PV -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
   kubectl patch pv $NEW_PV -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
   ```

4. **Move the original PVC name onto the Ceph PV**:
   ```sh
   kubectl -n $NS get pvc $OLD -o yaml > /tmp/$OLD.yaml        # keep labels/annotations for reference
   kubectl -n $NS delete pvc $OLD $TMP
   kubectl patch pv $NEW_PV --type json -p '[{"op":"remove","path":"/spec/claimRef"}]'

   kubectl -n $NS apply -f - <<EOF
   apiVersion: v1
   kind: PersistentVolumeClaim
   metadata:
     name: $OLD        # copy labels from /tmp/$OLD.yaml if the app selects PVCs by label
   spec:
     accessModes: [ReadWriteOnce]
     storageClassName: ceph-block
     volumeName: $NEW_PV
     resources: { requests: { storage: $SIZE } }
   EOF
   kubectl -n $NS get pvc $OLD    # Bound to $NEW_PV
   ```

5. **Change the StatefulSet template** (immutable field, so delete the STS object but keep the pods/PVCs):
   - Set the StorageClass to `ceph-block` in the app's `values-prod.yaml` (table above).
   - ```sh
     kubectl -n $NS delete sts $STS --cascade=orphan
     helm upgrade <release> <chart> -n $NS -f values-prod.yaml
     ```

6. **Verify** the app starts and the data is there. Keep the old Longhorn PV (`Retain`) for a few days,
   then delete it: `kubectl delete pv $OLD_PV` and remove the volume in the Longhorn UI.

Repeat for every PVC of the StatefulSet (`-0`, `-1`, ...). For a Deployment, skip step 5 and just
update `values-prod.yaml` if it references the StorageClass.

### Apps that can start empty (Prometheus, Loki, Airflow logs)

Skip the copy: update `values-prod.yaml`, delete the StatefulSet with `--cascade=orphan`, delete the PVCs,
`helm upgrade`. Ceph creates new volumes.

## 4. Kafka (Strimzi)

Strimzi does not allow changing the StorageClass of existing brokers. Use a node pool swap, no downtime:

1. Add a new `KafkaNodePool` with `storage.class: ceph-block` and the same role (broker).
2. Move partitions to the new brokers (Cruise Control `KafkaRebalance` with `mode: remove-brokers`,
   or `kafka-reassign-partitions.sh`).
3. When the old brokers hold no partitions, delete the old node pool and its PVCs.
4. Update `kafka-cluster/values.yaml` (`class: ceph-block`). Controllers (KRaft) follow the same steps.

## 5. CloudNativePG

Let CNPG rebuild the instances instead of copying files (needs `instances >= 2`, currently 3):

1. Set `cluster.storage.storageClass: ceph-block` (and `walStorage.storageClass` if enabled), `helm upgrade`.
   Existing PVCs are not changed; only new ones use Ceph.
2. For each **replica**, one at a time:
   ```sh
   kubectl cnpg destroy <cluster> <instance-number> -n <ns>   # deletes pod + PVC, CNPG recreates it on Ceph
   kubectl cnpg status <cluster> -n <ns>                      # wait until it is streaming again
   ```
3. `kubectl cnpg promote <cluster> <ceph-instance>` to move the primary to a Ceph instance, then destroy
   the old primary.

## 6. Switch the default StorageClass and remove Longhorn

When `kubectl get pvc -A | grep longhorn` is empty:

1. Make Ceph the default:
   - `longhorn-system/values-prod.yaml`: `persistence.defaultClass: false`, `helm upgrade longhorn`.
   - `rook-system/rook-ceph-cluster/values-prod.yaml`: `isDefault: true`, `helm upgrade rook-ceph-cluster`.
   - `kubectl get sc` shows only `ceph-block (default)`.
2. Check nothing is left in Longhorn (UI, or `kubectl -n longhorn-system get volumes.longhorn.io`).
   Delete the retained old PVs.
3. Uninstall Longhorn (the uninstall job refuses to run otherwise):
   ```sh
   kubectl -n longhorn-system patch settings.longhorn.io deleting-confirmation-flag \
     --type merge -p '{"value":"true"}'
   helm uninstall longhorn -n longhorn-system
   kubectl delete ns longhorn-system
   ```
4. On every node: `rm -rf /var/lib/longhorn` (frees the space).
5. Clean up the repo: remove `longhorn-system/`, the Longhorn row in `README.md`, and Longhorn notes
   in `loki/NOTE.md`, `kafka-cluster/README.md`.

## Rollback

Until step 6, rollback for one app = scale it down, point the PVC back to the old (retained) Longhorn PV
(same as step 3.4 with `$OLD_PV`), revert `values-prod.yaml`, recreate the StatefulSet.

## References

- [Rook: Block Storage](https://rook.io/docs/rook/latest/Storage-Configuration/Block-Storage-RBD/block-storage/)
- [Longhorn: Uninstall](https://longhorn.io/docs/latest/deploy/uninstall/)
- [Strimzi: Node pools](https://strimzi.io/docs/operators/latest/deploying#assembly-node-pools-str)
- [CloudNativePG: kubectl plugin](https://cloudnative-pg.io/documentation/current/kubectl-plugin/)
