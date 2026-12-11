# OpenSearch + Dashboards (Helm)

version: 3.7.0

## Pull chart

```sh
helm repo add opensearch https://opensearch-project.github.io/helm-charts
helm repo update
helm search repo opensearch
helm pull opensearch/opensearch --version 3.7.0 --untar
helm pull opensearch/opensearch-dashboards --version 3.7.0 --untar
```

## Images

```sh
docker pull opensearchproject/opensearch:3.7.0
docker pull opensearchproject/opensearch-dashboards:3.7.0
```
