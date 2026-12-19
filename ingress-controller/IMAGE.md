# Images: ingress-controller

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values-prod.yaml)

Check: `helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `registry.k8s.io/ingress-nginx/controller:v1.15.1` | controller (pinned by digest `sha256:594ceea7…`) |
| `registry.k8s.io/ingress-nginx/kube-webhook-certgen:v1.6.9` | admission webhook cert jobs (pinned by digest `sha256:01038e7d…`) |

## Notes

- Images are pinned by digest. `docker pull/push` keeps only one platform and changes the digest: copy with `crane copy` / `skopeo copy --all` to keep it, or set `digest: ""` (and `digestChroot`) in values-prod.yaml.
