# Loki v21.6.5

## Install using Helm

We're using Monolithic

1. Add chart repository

```
helm repo add grafana-community https://grafana-community.github.io/helm-charts
```

2. Update the chart repository

```
helm repo update
```

3. Deploy Loki

```
helm install loki grafana-community/loki -f values.yaml -n loki --create-namespace
```

## Pull chart

```sh
helm repo add grafana-community https://grafana-community.github.io/helm-charts
helm repo update
helm search repo grafana-community/loki
helm pull grafana-community/loki --version 21.6.5 --untar
```

## Images

Pull these images before installing (from `values-prod.yaml`):

| Used by                  | Image                                       |
| ------------------------ | ------------------------------------------- |
| Loki                     | `docker.io/grafana/loki:3.7.11`             |
| Loki rules sidecar       | `docker.io/kiwigrid/k8s-sidecar:2.14.3`     |
| Loki canary              | `docker.io/grafana/loki-canary:3.7.11`      |
| Chunks and results cache | `docker.io/library/memcached:1.6.45-alpine` |
| Cache metrics            | `docker.io/prom/memcached-exporter:v0.18.0` |

```
docker pull docker.io/grafana/loki:3.7.11
docker pull docker.io/kiwigrid/k8s-sidecar:2.14.3
docker pull docker.io/grafana/loki-canary:3.7.11
docker pull docker.io/library/memcached:1.6.45-alpine
docker pull docker.io/prom/memcached-exporter:v0.18.0
```

## Gateway: disabled

`gateway.enabled: false` in `values-prod.yaml`.

- Every client (Fluent Bit, Grafana) runs inside the cluster and calls the Loki Service directly, so the nginx gateway is just an extra hop.
- Log traffic inside the cluster never passes through the cluster's Envoy.
- Endpoints (Monolithic mode, one Service for both push and query):
  - Fluent Bit: `Host loki.loki.svc.cluster.local`, `Port 3100`
  - Grafana datasource: `http://loki.loki.svc.cluster.local:3100`
- Switch Fluent Bit and Grafana to these endpoints **before** running `helm upgrade`. Otherwise logs are delayed or lost.
- If loki-canary can't connect, set `lokiCanary.lokiurl: http://loki.loki.svc:3100`.

When something outside the cluster needs to call Loki (another cluster, a VM, an external Grafana, `logcli` from a laptop), add an Envoy route to the `loki` Service. You don't need to turn the gateway back on.

## Deployment mode: Monolithic

`read` / `write` / `backend` have `replicas: 0` because they are only used in SimpleScalable mode. In Monolithic mode, the `singleBinary` pods do everything. To scale, change `singleBinary.replicas`.

When to switch modes (Grafana's guidance on ingest volume):

| Mode                 | Ingest volume           |
| -------------------- | ----------------------- |
| Monolithic (current) | up to ~20 GB/day        |
| SimpleScalable       | ~20 GB/day to ~1 TB/day |
| Distributed          | above ~1 TB/day         |

Signs it's time to switch, even below these numbers:

- `singleBinary` pods get OOMKilled, or CPU and memory sit near their limits
- Queries over long time ranges are slow or time out
- Fluent Bit gets `429` / rate-limit errors
- Heavy queries slow down log ingestion

Check daily ingest volume:

```promql
sum(increase(loki_distributor_bytes_received_total[1d]))
```

When you outgrow Monolithic, go straight to **Distributed**. Grafana plans to deprecate SimpleScalable (check the release notes for your version), so this avoids migrating twice.

## Storage (PVC)

Logs are stored in S3 (MinIO), not on the PVC. Only the `singleBinary` pods get a PVC (memcached keeps its cache in RAM).

The PVC holds:

- WAL: logs received but not yet uploaded to S3
- TSDB index files waiting for upload, plus a local copy of the index used for queries
- Compactor working files (retention, deletes)
- Ruler files

Current setting: `singleBinary.persistence.size: 20Gi`, `storageClass: longhorn`, 3 replicas.

Recommended for the long term (up to ~20 GB/day of logs): **40Gi per pod, 120Gi total for 3 pods**.

- 20Gi is enough for normal use, but the WAL grows when S3 is down or slow. 40Gi gives a few hours of buffer at peak traffic.
- PVCs are hard to shrink later, so it's better to ask for a bit more up front.
- Longhorn keeps 3 copies of each volume by default, so 120Gi of PVC uses about **360Gi of real disk**. Check the number of replicas on the `longhorn` StorageClass.
- Alert when a PVC is more than 80% full: `kubelet_volume_stats_used_bytes / kubelet_volume_stats_capacity_bytes > 0.8`.

### References

- [Install](https://grafana.com/docs/loki/latest/setup/install/helm/)
