# Images: spark-system

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Operator (`spark-kubernetes-operator`, values.yaml)

Check: `cd spark-kubernetes-operator && helm template x . | grep image:`

| Image | Used by |
| --- | --- |
| `apache/spark-kubernetes-operator:1.0.0` | operator |
| `bitnamisecure/kubectl:latest` | hook job |

## Jobs

| Image | Used by |
| --- | --- |
| `apache/spark:4.1.3-scala2.13-java21-python3-ubuntu` | base of `Dockerfile` (`SPARK_IMAGE`) |
| `alpine:3.24` | jar download stage in `Dockerfile` |
| `spark:4.1.3` | base of `example-jobs/lakehouse/Dockerfile` |

## Built here

| Image | FROM | File |
| --- | --- | --- |
| Spark + Iceberg/Hadoop-AWS/JDBC jars | `apache/spark:4.1.3-scala2.13-java21-python3-ubuntu` | `Dockerfile` |
| registry.local/dwh/iceberg-maintenance:1.0.0 | `(built here)` | `used by SparkApplication.yaml` |

## Notes

- `Dockerfile` downloads jars from Maven Central at build time (Iceberg 1.12.0, Hadoop 3.4.2, AWS SDK 2.29.52, Kafka client, JDBC drivers): the build needs Maven access or a mirror.
