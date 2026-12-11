# kube-prometheus-stack (Helm)

version: 88.5.0

## Pull chart

```sh
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm search repo prometheus-community/kube-prometheus-stack
helm pull prometheus-community/kube-prometheus-stack --version 88.5.0 --untar
```

## Images

```sh
docker pull quay.io/prometheus-operator/prometheus-operator:v0.93.1
docker pull quay.io/prometheus-operator/prometheus-config-reloader:v0.93.1
docker pull quay.io/prometheus-operator/admission-webhook:v0.93.1
docker pull ghcr.io/jkroepke/kube-webhook-certgen:1.8.5
docker pull quay.io/prometheus/prometheus:v3.14.0-distroless
docker pull quay.io/prometheus/alertmanager:v0.34.0
docker pull quay.io/thanos/thanos:v0.42.4
docker pull docker.io/grafana/grafana:13.2.0
docker pull docker.io/kiwigrid/k8s-sidecar:2.10.1
docker pull docker.io/curlimages/curl:8.21.0
docker pull docker.io/library/busybox:1.38.0
docker pull registry.k8s.io/kube-state-metrics/kube-state-metrics:v2.20.0
docker pull quay.io/prometheus/node-exporter:v1.12.1
```
