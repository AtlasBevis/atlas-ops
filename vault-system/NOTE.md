# Vault + Vault Secrets Operator (Helm)

version: vault 0.33.0, vault-secrets-operator 1.4.0

## Pull chart

```sh
helm repo add hashicorp https://helm.releases.hashicorp.com
helm repo update
helm search repo hashicorp/vault
helm pull hashicorp/vault --version 0.33.0 --untar
helm pull hashicorp/vault-secrets-operator --version 1.4.0 --untar
```

## Images

```sh
docker pull hashicorp/vault:1.21.2
docker pull hashicorp/vault-k8s:1.7.2
docker pull hashicorp/vault-secrets-operator:1.4.0
docker pull quay.io/brancz/kube-rbac-proxy:v0.18.1
```
