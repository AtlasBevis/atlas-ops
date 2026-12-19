# Rook (CEPH)

version: v1.21.4 (operator and cluster must use the same version)

Migrating from Longhorn: see [MIGRATION.md](MIGRATION.md).

Rook has 2 charts, install in this order:

1. `rook-ceph`: operator and CRDs
2. `rook-ceph-cluster`: CephCluster, pools, StorageClass

## Install Helm

1. Pull chart

```sh
helm repo add rook-release https://charts.rook.io/release
helm repo update
helm search repo rook-release
helm pull rook-release/rook-ceph --version 1.21.4 --untar
helm pull rook-release/rook-ceph-cluster --version 1.21.4 --untar
```

Then copy `values.yaml` to `values-prod.yaml` in each chart folder.

2. Install operator `rook-ceph`

Settings to review in `rook-ceph/values-prod.yaml`: `resources`, `imagePullSecrets` (secret must exist in `rook-system` first), `monitoring.enabled` (needs kube-prometheus-stack CRDs). CSI drivers are managed by the ceph-csi-operator subchart in v1.21.

```sh
helm install rook-ceph ./rook-ceph \
  -n rook-system --create-namespace \
  -f rook-ceph/values-prod.yaml

kubectl -n rook-system get pods -w   # wait until rook-ceph-operator is Running
```

3. Install cluster `rook-ceph-cluster`

Key settings in `rook-ceph-cluster/values-prod.yaml`:

```yaml
operatorNamespace: rook-system

toolbox:
  enabled: true

cephClusterSpec:
  mon:
    count: 3
  mgr:
    count: 2
  dashboard:
    enabled: true
    ssl: false
  storage:
    useAllNodes: false
    useAllDevices: false
    nodes:
      - name: "worker-1"
        devices:
          - name: "sdb"
      - name: "worker-2"
        devices:
          - name: "sdb"
      - name: "worker-3"
        devices:
          - name: "sdb"

cephBlockPools:
  - name: ceph-blockpool
    storageClass:
      isDefault: false # Longhorn is the default


# Disable if CephFS / S3 are not needed
# cephFileSystems: []
# cephObjectStores: []
```

```sh
helm install rook-ceph-cluster ./rook-ceph-cluster \
  -n rook-system \
  --set operatorNamespace=rook-system \
  -f rook-ceph-cluster/values-prod.yaml
```

## Images

From [images.txt](https://github.com/rook/rook/blob/v1.21.4/deploy/examples/images.txt).

1. Operator (chart `rook-ceph`)

```sh
docker pull docker.io/rook/ceph:v1.21.4
```

2. Ceph cluster (chart `rook-ceph-cluster`: mon, mgr, osd, toolbox)

```sh
docker pull quay.io/ceph/ceph:v20.2.4
```

3. CSI driver (deployed by the operator, needed for PVCs)

```sh
docker pull quay.io/cephcsi/ceph-csi-operator:v1.1.0
docker pull quay.io/cephcsi/cephcsi:v3.18.1
docker pull registry.k8s.io/sig-storage/csi-node-driver-registrar:v2.18.0
docker pull registry.k8s.io/sig-storage/csi-provisioner:v6.3.0
docker pull registry.k8s.io/sig-storage/csi-attacher:v4.13.0
docker pull registry.k8s.io/sig-storage/csi-resizer:v2.2.1
docker pull registry.k8s.io/sig-storage/csi-snapshotter:v8.6.0
docker pull registry.k8s.io/sig-storage/csi-snapshot-metadata:v1.1.0
docker pull quay.io/csiaddons/k8s-sidecar:v0.15.1
```

4. Optional

```sh
# Object storage via COSI
docker pull quay.io/ceph/cosi:v0.1.4
docker pull gcr.io/k8s-staging-sig-storage/objectstorage-sidecar:v0.2.2

# NVMe-oF gateway
docker pull quay.io/ceph/nvmeof:1.5
```

## Verify

```sh
kubectl -n rook-system get cephcluster   # HEALTH_OK, Ready
kubectl -n rook-system get pods          # mon, mgr, osd-* Running
kubectl -n rook-system exec -it deploy/rook-ceph-tools -- ceph status
kubectl -n rook-system exec -it deploy/rook-ceph-tools -- ceph osd tree
kubectl get sc                         # ceph-block
```

Dashboard (user `admin`):

```sh
kubectl -n rook-system get secret rook-ceph-dashboard-password \
  -o jsonpath="{['data']['password']}" | base64 -d
kubectl -n rook-system port-forward svc/rook-ceph-mgr-dashboard 7000:7000
```

Test PVC:

```sh
kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: test-ceph, namespace: default }
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: ceph-block
  resources: { requests: { storage: 1Gi } }
EOF
kubectl get pvc test-ceph   # Bound
kubectl delete pvc test-ceph
```

## Upgrade / Uninstall

- Upgrade: pull the new version, then `helm upgrade` the operator first, then the cluster.
- Uninstall: remove `rook-ceph-cluster` first, then `rook-ceph`. Then on every node delete `/var/lib/rook` and wipe the disks before reinstalling.

## References

- [Prerequisites](https://rook.io/docs/rook/latest/Getting-Started/Prerequisites/prerequisites/)
- [Operator Helm Chart](https://rook.io/docs/rook/latest/Helm-Charts/operator-chart/)
- [Ceph Cluster Helm Chart](https://rook.io/docs/rook/latest/Helm-Charts/ceph-cluster-chart/)
- [Cleanup](https://rook.io/docs/rook/latest/Storage-Configuration/ceph-teardown/)
