# Images: longhorn-system

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values-prod.yaml)

Check: `helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `docker.io/longhornio/longhorn-manager:v1.4.0` | manager |
| `docker.io/longhornio/longhorn-engine:v1.4.0` | engine |
| `docker.io/longhornio/longhorn-instance-manager:v1.4.0` | instance manager |
| `docker.io/longhornio/longhorn-share-manager:v1.4.0` | RWX share manager |
| `docker.io/longhornio/longhorn-ui:v1.4.0` | UI |
| `docker.io/longhornio/backing-image-manager:v1.4.0` | backing images |
| `docker.io/longhornio/support-bundle-kit:v0.0.17` | support bundle |
| `docker.io/longhornio/csi-attacher:v3.4.0` | CSI |
| `docker.io/longhornio/csi-provisioner:v2.1.2` | CSI |
| `docker.io/longhornio/csi-resizer:v1.3.0` | CSI |
| `docker.io/longhornio/csi-snapshotter:v5.0.1` | CSI |
| `docker.io/longhornio/csi-node-driver-registrar:v2.5.0` | CSI |
| `docker.io/longhornio/livenessprobe:v2.8.0` | CSI |

## Notes

- The manager starts engine / instance-manager / share-manager / CSI pods itself from the names it gets as args: all of them must be in the mirror before install.
