# Images: rook-system

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## rook-ceph operator (values-prod.yaml)

Check: `cd rook-ceph && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `docker.io/rook/ceph:v1.21.4` | operator |
| `quay.io/cephcsi/ceph-csi-operator:v1.1.0` | CSI operator |
| `quay.io/cephcsi/cephcsi:v3.18.1` | CSI plugin |
| `quay.io/csiaddons/k8s-sidecar:v0.15.1` | CSI addons |
| `registry.k8s.io/sig-storage/csi-attacher:v4.13.0` | CSI |
| `registry.k8s.io/sig-storage/csi-provisioner:v6.3.0` | CSI |
| `registry.k8s.io/sig-storage/csi-resizer:v2.2.1` | CSI |
| `registry.k8s.io/sig-storage/csi-snapshotter:v8.6.0` | CSI |
| `registry.k8s.io/sig-storage/csi-node-driver-registrar:v2.18.0` | CSI |

## rook-ceph-cluster (values-prod.yaml)

Check: `cd rook-ceph-cluster && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `quay.io/ceph/ceph:v20.2.4` | mon, mgr, osd, mds, rgw, toolbox |

## Notes

- CSI images are passed to the operator as config, not as `image:`: grep the rendered output for `registry.k8s.io` / `quay.io` to see them.
