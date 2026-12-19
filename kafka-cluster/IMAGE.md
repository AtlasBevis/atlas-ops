# Images: kafka-cluster

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values.yaml), images come from the Strimzi operator

| Image | Used by |
| --- | --- |
| `quay.io/strimzi/kafka:1.0.1-kafka-4.2.0` | brokers/controllers, exporter, cruise control (`kafka.version: 4.2.0`) |
| `quay.io/strimzi/operator:1.0.1` | entity operator |

## Notes

- The chart has only Strimzi CRs, no `image:` fields. See ../kafka-system/IMAGE.md.
