# Images: flink-system

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Operator (`helm/flink-kubernetes-operator`, values-prod.yaml)

Check: `cd helm/flink-kubernetes-operator && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `ghcr.io/apache/flink-kubernetes-operator:1c895a3` | operator + webhook (chart 1.16.1, tag is a commit hash) |

## Cluster (`helm/flink-cluster`, values-prod.yaml)

Check: `cd helm/flink-cluster && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `flink:2.3.1-java17` | JobManager, TaskManager, SQL Gateway; base of `helm/flink-cluster/image/Dockerfile` |

## Built here

| Image | FROM | File |
| --- | --- | --- |
| flink + S3/Prometheus plugins + Kafka/Avro connectors | `flink:2.3.1-java17` | `helm/flink-cluster/image/Dockerfile` |

## Notes

- The image Dockerfile downloads at build time (Maven Central, or a mirror of it): `flink-sql-connector-kafka-5.1.0-2.3.jar`, `flink-sql-avro-confluent-registry-2.3.1.jar` from https://repo1.maven.org/maven2/org/apache/flink/
- After mirroring: `image.repository` in both values-prod.yaml, `FROM` in the Dockerfile.
