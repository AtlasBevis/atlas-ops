# Argo CD (Helm)

version: 9.5.14

## Pull chart

```sh
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
helm search repo argo/argo-cd
helm pull argo/argo-cd --version 9.5.14 --untar
```

## Images

Upstream images (`values-prod.yaml` already points to the private registry).

```sh
docker pull quay.io/argoproj/argocd:v3.4.2
docker pull ecr-public.aws.com/docker/library/redis:8.2.3-alpine
docker pull ghcr.io/dexidp/dex:v2.45.1
```
