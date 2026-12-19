# Images: argocd

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values-prod.yaml)

Check: `helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `quay.io/argoproj/argocd:v3.4.2` | server, repo-server, application-controller, applicationset, notifications |
| `ecr-public.aws.com/docker/library/redis:8.2.3-alpine` | redis |

## Notes

- values-prod.yaml points to a mirror: `dockerhub/infras/argocd:v3.4.2` and `dockerhub/infas/redis:8.2.3-alpine`. Note **`infas` vs `infras`**: check which path is right in the registry.
