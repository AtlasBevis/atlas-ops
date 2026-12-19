# Images: postgres

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## CloudNativePG operator (`helm/postgres-operator`, values-prod.yaml)

Check: `cd helm/postgres-operator && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `ghcr.io/cloudnative-pg/cloudnative-pg:1.30.0` | operator (also copied into each instance pod as bootstrap) |

## Cluster (`helm/postgres-cluster/cluster`, values-prod.yaml)

Check: `cd helm/postgres-cluster/cluster && helm template x . -f values-prod.yaml | grep -E 'image|imageName'`

| Image | Used by |
| --- | --- |
| `ghcr.io/cloudnative-pg/postgresql:16` | PostgreSQL instances (`imageName`) |
| `alpine:3.17` | `helm test` ping job only |

## Docker Compose (`docker/`, local only)

| Image | Used by |
| --- | --- |
| `postgres:18.1` | postgres |

## Notes

- `ghcr.io/cloudnative-pg/postgresql:16` is a moving tag: pin a full version (e.g. `16.x-<date>`) before mirroring.
