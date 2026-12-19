# Images: monitoring

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## kube-prometheus-stack (values-prod.yaml)

Check: `cd kube-prometheus-stack && helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `quay.io/prometheus-operator/prometheus-operator:v0.93.1` | operator |
| `quay.io/prometheus-operator/prometheus-config-reloader:v0.93.1` | sidecar the operator adds to Prometheus/Alertmanager |
| `quay.io/prometheus/prometheus:v3.14.0-distroless` | Prometheus (made by the operator) |
| `quay.io/prometheus/alertmanager:v0.34.0` | Alertmanager (made by the operator) |
| `quay.io/thanos/thanos:v0.42.4` | Thanos sidecar / ruler (made by the operator) |
| `quay.io/prometheus/node-exporter:v1.12.1-distroless` | node-exporter |
| `registry.k8s.io/kube-state-metrics/kube-state-metrics:v2.20.0` | kube-state-metrics |
| `docker.io/grafana/grafana:13.2.0` | Grafana |
| `quay.io/kiwigrid/k8s-sidecar:2.10.1` | Grafana dashboard/datasource sidecar |
| `ghcr.io/jkroepke/kube-webhook-certgen:1.8.5` | admission webhook cert jobs |
