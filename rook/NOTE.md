# Rook (CEPH)

version: v1.21.4 (operator và cluster phải cùng version)

Rook gồm 2 chart, cài theo thứ tự:

1. `rook-ceph`: operator và CRDs
2. `rook-ceph-cluster`: CephCluster, pools, StorageClass

## Install Helm

1. Add the repository

```sh
helm repo add rook-release https://charts.rook.io/release
helm repo update
helm search repo rook-release
```

2. Pull chart

```sh
cd rook
export ROOK_VERSION=1.21.4   # chart rook-ceph-cluster không có tiền tố "v"

helm pull rook-release/rook-ceph         --version $ROOK_VERSION --untar --untardir .
helm pull rook-release/rook-ceph-cluster --version $ROOK_VERSION --untar --untardir .

cp rook-ceph/values.yaml          rook-ceph/values-prod.yaml
cp rook-ceph-cluster/values.yaml  rook-ceph-cluster/values-prod.yaml
```

3. Cài operator `rook-ceph`

Những chỗ nên chỉnh trong `rook-ceph/values-prod.yaml`: `resources`, `csi.enableRbdDriver`, `csi.enableCephfsDriver`, `monitoring.enabled`.

```sh
helm install rook-ceph ./rook-ceph \
  -n rook-ceph --create-namespace \
  -f rook-ceph/values-prod.yaml

kubectl -n rook-ceph get pods -w   # chờ đến khi rook-ceph-operator ở trạng thái Running
```

4. Cài cluster `rook-ceph-cluster`

Những chỗ quan trọng trong `rook-ceph-cluster/values-prod.yaml`:

```yaml
operatorNamespace: rook-ceph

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
      isDefault: false # Longhorn đang là default


# Không cần CephFS hoặc S3 thì tắt
# cephFileSystems: []
# cephObjectStores: []
```

```sh
helm install rook-ceph-cluster ./rook-ceph-cluster \
  -n rook-ceph \
  --set operatorNamespace=rook-ceph \
  -f rook-ceph-cluster/values-prod.yaml
```

## Verify

```sh
kubectl -n rook-ceph get cephcluster   # HEALTH_OK, Ready
kubectl -n rook-ceph get pods          # mon, mgr, osd-* Running
kubectl -n rook-ceph exec -it deploy/rook-ceph-tools -- ceph status
kubectl -n rook-ceph exec -it deploy/rook-ceph-tools -- ceph osd tree
kubectl get sc                         # ceph-block
```

Dashboard (user `admin`):

```sh
kubectl -n rook-ceph get secret rook-ceph-dashboard-password \
  -o jsonpath="{['data']['password']}" | base64 -d
kubectl -n rook-ceph port-forward svc/rook-ceph-mgr-dashboard 7000:7000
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

- Upgrade: pull version mới, rồi `helm upgrade` operator trước, cluster sau.
- Uninstall: xoá `rook-ceph-cluster` trước, `rook-ceph` sau. Sau đó trên mỗi node xoá `/var/lib/rook` và wipe disk thì mới cài lại được.

## Tài liệu tham khảo

- [Prerequisites](https://rook.io/docs/rook/latest/Getting-Started/Prerequisites/prerequisites/)
- [Operator Helm Chart](https://rook.io/docs/rook/latest/Helm-Charts/operator-chart/)
- [Ceph Cluster Helm Chart](https://rook.io/docs/rook/latest/Helm-Charts/ceph-cluster-chart/)
- [Cleanup](https://rook.io/docs/rook/latest/Storage-Configuration/ceph-teardown/)
- Helm repo: `https://charts.rook.io/release`
