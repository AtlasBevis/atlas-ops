# Images: vault-system

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## vault (values-prod.yaml)

Check: `cd vault && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `hashicorp/vault:1.21.2` | vault server |
| `hashicorp/vault-k8s:1.7.2` | agent injector |

## vault-secrets-operator (values-prod.yaml)

Check: `cd vault-secrets-operator && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `hashicorp/vault-secrets-operator:1.4.0` | operator |
| `quay.io/brancz/kube-rbac-proxy:v0.18.1` | metrics proxy |

## Notes

- `vault-secrets/` holds only CRs (no images).
