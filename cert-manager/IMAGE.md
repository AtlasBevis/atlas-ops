# Images: cert-manager

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (`helm/`, values-prod.yaml)

Check: `cd helm && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `quay.io/jetstack/cert-manager-controller:v1.21.0` | controller |
| `quay.io/jetstack/cert-manager-webhook:v1.21.0` | webhook |
| `quay.io/jetstack/cert-manager-cainjector:v1.21.0` | cainjector |
| `quay.io/jetstack/cert-manager-startupapicheck:v1.21.0` | post-install check job |
| `quay.io/jetstack/cert-manager-acmesolver:v1.21.0` | ACME HTTP-01 solver pods (passed to the controller as an arg) |
