# Images: elk-stack

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Docker Compose

| Image | Used by |
| --- | --- |
| `docker.elastic.co/elasticsearch/elasticsearch:8.15.0` | elasticsearch (`STACK_VERSION` in .env) |
| `docker.elastic.co/kibana/kibana:8.15.0` | kibana |
| `docker.elastic.co/logstash/logstash:8.15.0` | logstash |
| `docker.elastic.co/beats/filebeat:9.2.2` | filebeat/ |
| `fluent/fluent-bit:4.2.0` | fluent-bit/ |
