# cert-manager (Helm)

version: v1.21.0

## Pull chart

```sh
helm repo add jetstack https://charts.jetstack.io
helm repo update
helm search repo jetstack/cert-manager
helm pull jetstack/cert-manager --version v1.21.0 --untar
```

## Images

```sh
docker pull quay.io/jetstack/cert-manager-controller:v1.21.0
docker pull quay.io/jetstack/cert-manager-webhook:v1.21.0
docker pull quay.io/jetstack/cert-manager-cainjector:v1.21.0
docker pull quay.io/jetstack/cert-manager-acmesolver:v1.21.0
docker pull quay.io/jetstack/cert-manager-startupapicheck:v1.21.0
```
