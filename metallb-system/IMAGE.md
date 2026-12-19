# Images: metallb-system

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values-prod.yaml)

Check: `helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `quay.io/metallb/controller:v0.16.1` | controller |
| `quay.io/metallb/speaker:v0.16.1` | speaker |
