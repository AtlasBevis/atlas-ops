# Strimzi Kafka Operator (Helm)

version: 1.0.1

## Pull chart

```sh
helm repo add strimzi https://strimzi.io/charts/
helm repo update
helm search repo strimzi/strimzi-kafka-operator
helm pull strimzi/strimzi-kafka-operator --version 1.0.1 --untar
```

## Images

Kafka image: pull only the Kafka version your cluster uses. `buildah`, `kaniko-executor`, `maven-builder` are only needed for KafkaConnect builds.

```sh
docker pull quay.io/strimzi/operator:1.0.1
docker pull quay.io/strimzi/kafka:1.0.1-kafka-4.2.0
docker pull quay.io/strimzi/kafka:1.0.1-kafka-4.1.2
docker pull quay.io/strimzi/kafka-bridge:1.0.0
docker pull quay.io/strimzi/buildah:1.0.1
docker pull quay.io/strimzi/kaniko-executor:1.0.1
docker pull quay.io/strimzi/maven-builder:1.0.1
```
