# Images: loki

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values-prod.yaml)

Check: `helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `docker.io/grafana/loki:3.7.11` | loki (all targets) |
| `docker.io/grafana/loki-canary:3.7.11` | canary |
| `docker.io/library/memcached:1.6.45-alpine` | chunks/results cache |
| `docker.io/prom/memcached-exporter:v0.18.0` | cache metrics |
| `docker.io/kiwigrid/k8s-sidecar:2.14.3` | rules sidecar |

## Notes

- values-prod.yaml uses the mirror `dockerhub.company.com.vn/dwh/<name>:<tag>` for all of them.
