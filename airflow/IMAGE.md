# Images: airflow

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (`helm/`, values-prod.yaml)

Check: `cd helm && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `apache/airflow:3.3.1` | scheduler, api-server, dag-processor, triggerer, workers, migrate/create-user jobs |

## Docker Compose (`docker/`, local only)

| Image | Used by |
| --- | --- |
| `apache/airflow:3.3.2` | all services (`AIRFLOW_IMAGE_NAME` default) |

## Built here

| Image | FROM | File |
| --- | --- | --- |
| custom airflow image | `apache/airflow:3.3.1` | `Dockerfile` |

## Notes

- `helm/dockerfiles/` (pgbouncer, pgbouncer-exporter) are upstream chart build files, not used in prod.
