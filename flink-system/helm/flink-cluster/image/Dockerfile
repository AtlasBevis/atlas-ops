FROM dockerhub.vietcredit.com.vn/dwh/flink:2.3.1-java17

# Must match the base image tag above.
ARG FLINK_VERSION=2.3.1
ARG KAFKA_CONNECTOR_VERSION=5.1.0-2.3
ARG MAVEN=https://repo1.maven.org/maven2/org/apache/flink

# S3A filesystem for checkpoints/savepoints/HA on MinIO (plugins must sit in their own folder).
RUN mkdir -p /opt/flink/plugins/s3-fs-hadoop \
    && cp /opt/flink/opt/flink-s3-fs-hadoop-${FLINK_VERSION}.jar /opt/flink/plugins/s3-fs-hadoop/

# Prometheus metrics reporter (usually already in plugins/; copy from opt/ if not).
RUN if ! ls /opt/flink/plugins/metrics-prometheus/*.jar >/dev/null 2>&1; then \
      mkdir -p /opt/flink/plugins/metrics-prometheus \
      && cp /opt/flink/opt/flink-metrics-prometheus-${FLINK_VERSION}.jar /opt/flink/plugins/metrics-prometheus/; \
    fi

ADD --chown=flink:flink ${MAVEN}/flink-sql-connector-kafka/${KAFKA_CONNECTOR_VERSION}/flink-sql-connector-kafka-${KAFKA_CONNECTOR_VERSION}.jar /opt/flink/lib/
ADD --chown=flink:flink ${MAVEN}/flink-sql-avro-confluent-registry/${FLINK_VERSION}/flink-sql-avro-confluent-registry-${FLINK_VERSION}.jar /opt/flink/lib/
