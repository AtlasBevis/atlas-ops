# Kafka UI - kafbat (Helm)

version: 1.6.4

## Pull chart

```sh
helm repo add kafbat-ui https://kafbat.github.io/helm-charts
helm repo update
helm search repo kafbat-ui/kafka-ui
helm pull kafbat-ui/kafka-ui --version 1.6.4 --untar
```

## Images

```sh
docker pull ghcr.io/kafbat/kafka-ui:v1.5.0
```
