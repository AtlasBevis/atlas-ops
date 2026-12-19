# Images: fluent-bit

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values-prod.yaml)

Check: `helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `cr.fluentbit.io/fluent/fluent-bit:5.1.0` | DaemonSet |
| `busybox:latest` | `helm test` pod only |
