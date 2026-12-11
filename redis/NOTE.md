# Redis - Bitnami (Helm)

version: 27.0.18

## Pull chart

Bitnami chart via OCI (no `helm repo add` needed):

```sh
helm pull oci://registry-1.docker.io/bitnamicharts/redis --version 27.0.18 --untar
```

## Images

⚠️ `values-prod.yaml` uses the `latest` tag: pin a real tag before mirroring.

```sh
docker pull registry-1.docker.io/bitnami/redis:latest
docker pull registry-1.docker.io/bitnami/redis-sentinel:latest
docker pull registry-1.docker.io/bitnami/redis-exporter:latest
docker pull registry-1.docker.io/bitnami/os-shell:latest
docker pull registry-1.docker.io/bitnami/kubectl:latest
```
