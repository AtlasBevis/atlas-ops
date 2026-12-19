# Images: kafka-connect

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values.yaml)

Check: `helm template x . | grep image:`

| Image | Used by |
| --- | --- |
| `dockerhub.company.com.vn/bevisdev/kafka:4.2.0` | KafkaConnect (built here) |

## Built here

| Image | FROM | File |
| --- | --- | --- |
| Kafka Connect + connectors | `quay.io/strimzi/kafka:1.0.1-kafka-4.2.0` | `Dockerfile` |
