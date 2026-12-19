# Images: openmetadata

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values-prod.yaml)

Check: `helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `docker.getcollate.io/openmetadata/server:1.13.0` | server + migrations |
| `busybox:latest` | `helm test` pod only |
