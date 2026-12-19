# Images: redis

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (`helm/`, values-prod.yaml)

Check: `cd helm && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `registry-1.docker.io/bitnami/redis@sha256:08863c2c…` | redis master/replicas |
| `registry-1.docker.io/bitnami/redis-sentinel@sha256:ae75dd69…` | sentinel |
| `registry-1.docker.io/bitnami/kubectl:latest` | kubectl job/sidecar |

## Docker Compose (`docker/`, local only)

| Image | Used by |
| --- | --- |
| `redis:8-alpine` | redis |

## Notes

- values-prod.yaml does not render today: the chart refuses `sentinel.masterService.enabled` without `rbac.create`, `serviceAccount.create` and `replica.automountServiceAccountToken`. The list above was taken with those set.
- Images are pinned by digest (copy with `crane copy` / `skopeo copy --all`). Bitnami moved free images to `bitnamilegacy/*` (2025): check they can still be pulled.
