# Images: opensearch-system

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## opensearch (values-prod.yaml)

Check: `cd opensearch && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `opensearchproject/opensearch:3.7.0` | nodes |
| `busybox:latest` | init containers (fsgroup, sysctl) |

## opensearch-dashboards (values-prod.yaml)

Check: `cd opensearch-dashboards && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `opensearchproject/opensearch-dashboards:3.7.0` | dashboards |

## Notes

- `busybox:latest` runs in init containers: pin a tag in values-prod.yaml so the mirror is stable.
