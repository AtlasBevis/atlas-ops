# Hi there 👋

## Thanks for reading — I hope this repository will be helpful to you.

![Docker](https://img.shields.io/badge/Docker-Ready-blue?style=for-the-badge&logo=docker)
![PRs Welcome](https://img.shields.io/badge/PRs-Welcome-brightgreen?style=for-the-badge)
![Made with ❤️](https://img.shields.io/badge/Made%20with-❤️-ff69b4?style=for-the-badge)

A collection of real-world **Docker** and **Docker Compose** deployment templates that I’ve built and used in production and internal company environments.  
Useful for learning, reusing, or quickly bootstrapping new services.

## Helm charts

| Component                 | Chart                       | Version | Folder                                                                             |
| ------------------------- | --------------------------- | ------- | ---------------------------------------------------------------------------------- |
| Airflow                   | `airflow`                   | 1.22.0  | [airflow/helm](airflow/helm)                                                       |
| Argo CD                   | `argo-cd`                   | 9.5.14  | [argocd](argocd)                                                                   |
| cert-manager              | `cert-manager`              | v1.21.0 | [cert-manager/helm](cert-manager/helm)                                             |
| Envoy Gateway             | `gateway-helm`              | v1.9.0  | [envoy-gateway](envoy-gateway)                                                     |
| Fluent Bit                | `fluent-bit`                | 0.58.0  | [fluent-bit](fluent-bit)                                                           |
| GitLab Runner             | `gitlab-runner`             | 0.90.1  | [gitlab-runner/helm](gitlab-runner/helm)                                           |
| Ingress NGINX             | `ingress-nginx`             | 4.15.1  | [ingress-controller](ingress-controller)                                           |
| Strimzi Kafka Operator    | `strimzi-kafka-operator`    | 1.0.1   | [kafka-system/strimzi](kafka-system/strimzi)                                       |
| Kafka UI                  | `kafka-ui`                  | 1.6.4   | [kafka-ui](kafka-ui)                                                               |
| Loki                      | `loki`                      | 21.6.5  | [loki](loki)                                                                       |
| Longhorn                  | `longhorn`                  | 1.12.0  | [longhorn-system](longhorn-system)                                                 |
| MetalLB                   | `metallb`                   | 0.16.1  | [metallb-system](metallb-system)                                                   |
| Prometheus + Grafana      | `kube-prometheus-stack`     | 88.5.0  | [monitoring/kube-prometheus-stack](monitoring/kube-prometheus-stack)               |
| OpenMetadata              | `openmetadata`              | 1.13.0  | [openmetadata](openmetadata)                                                       |
| OpenSearch                | `opensearch`                | 3.7.0   | [opensearch-system/opensearch](opensearch-system/opensearch)                       |
| OpenSearch Dashboards     | `opensearch-dashboards`     | 3.7.0   | [opensearch-system/opensearch-dashboards](opensearch-system/opensearch-dashboards) |
| CloudNativePG operator    | `cloudnative-pg`            | 0.29.0  | [postgres/helm/postgres-operator](postgres/helm/postgres-operator)                 |
| CloudNativePG cluster     | `cluster`                   | 0.7.0   | [postgres/helm/postgres-cluster/cluster](postgres/helm/postgres-cluster/cluster)   |
| Redis (Bitnami)           | `redis`                     | 27.0.18 | [redis/helm](redis/helm)                                                           |
| Rook Ceph operator        | `rook-ceph`                 | 1.21.4  | [rook/rook-ceph](rook/rook-ceph)                                                   |
| Rook Ceph cluster         | `rook-ceph-cluster`         | 1.21.4  | [rook/rook-ceph-cluster](rook/rook-ceph-cluster)                                   |
| Spark Kubernetes Operator | `spark-kubernetes-operator` | 1.8.0   | [spark-system/spark-kubernetes-operator](spark-system/spark-kubernetes-operator)   |
| Trino                     | `trino`                     | 1.45.0  | [trino](trino)                                                                     |
| Vault                     | `vault`                     | 0.33.0  | [vault-system/vault](vault-system/vault)                                           |
| Vault Secrets Operator    | `vault-secrets-operator`    | 1.4.0   | [vault-system/vault-secrets-operator](vault-system/vault-secrets-operator)         |

### In-house charts

| Chart                           | Folder                                                   |
| ------------------------------- | -------------------------------------------------------- |
| `builder`                       | [builder](builder)                                       |
| `dbt`                           | [dbt](dbt)                                               |
| `gateway-api`                   | [gateway-api](gateway-api)                               |
| `applications` (GitOps)         | [gitops](gitops)                                         |
| `kafka` (Strimzi Kafka cluster) | [kafka-cluster](kafka-cluster)                           |
| `kafka-connect`                 | [kafka-connect](kafka-connect)                           |
| `vault-secrets`                 | [vault-system/vault-secrets](vault-system/vault-secrets) |
