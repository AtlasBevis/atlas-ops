# Images: kafka-system

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Strimzi operator (`strimzi/`, values-prod.yaml)

Check: `cd strimzi && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `quay.io/strimzi/operator:1.0.1` | cluster operator, entity operator (topic/user) |
| `quay.io/strimzi/kafka:1.0.1-kafka-4.2.0` | Kafka brokers/controllers, Kafka Exporter, Cruise Control (picked by `version: 4.2.0` in ../kafka-cluster) |

## Strimzi, only if used

| Image | Used by |
| --- | --- |
| `quay.io/strimzi/kafka-bridge:1.0.0` | KafkaBridge |
| `quay.io/strimzi/kaniko-executor:1.0.1 / quay.io/strimzi/buildah:1.0.1 / quay.io/strimzi/maven-builder:1.0.1` | KafkaConnect `spec.build` |

## Docker Compose (`docker/`, `connector/hdfs/`, local only)

| Image | Used by |
| --- | --- |
| `confluentinc/cp-kafka:8.1.0` | kafka |
| `provectuslabs/kafka-ui:latest` | kafka-ui |
| `confluentinc/cp-kafka-connect:8.1.0` | HDFS connector test |

## Notes

- The operator env also lists `quay.io/strimzi/kafka:1.0.1-kafka-4.1.x`: only needed if a cluster runs that Kafka version.
