# flink-cluster

Flink **session cluster** (`FlinkDeployment`, standalone mode) for the realtime dashboard, plus a
SQL Gateway that submits SQL jobs to it, and optional `FlinkSessionJob`s for JAR jobs.

| Part            | Value                                                       |
| --------------- | ----------------------------------------------------------- |
| Flink           | `2.3.1` (`flinkVersion: v2_3`)                              |
| Image           | `flink:2.3.1-java17` (official, Docker Hub)                 |
| Namespace       | `flink-jobs`                                                |
| State           | RocksDB, incremental checkpoints every 60s on MinIO         |
| HA              | Kubernetes HA, 2 JobManagers (leader + standby) in prod     |
| Metrics         | Prometheus reporter on `:9249`, scraped by a PodMonitor     |

## Production deploy

### 1. Prerequisites

```sh
# Operator running and watching flink-jobs (see ../../NOTE.md)
kubectl get pods -n flink-system
kubectl get crd flinkdeployments.flink.apache.org flinksessionjobs.flink.apache.org

# Service account for jobs, made by the operator chart in each watched namespace
kubectl get sa flink -n flink-jobs

# Secrets the cluster reads
kubectl get secret dockerhub-regcred minio -n flink-jobs

# PodMonitor CRD (prometheus-stack)
kubectl get crd podmonitors.monitoring.coreos.com
```

- `sa/flink` missing: the operator was installed with `watchNamespaces: []`, so the SA only
  exists in the operator namespace. Reinstall/upgrade the operator with
  `--set watchNamespaces="{flink-jobs}"`.
- MinIO: bucket `flink` must exist, and the `minio` key must be allowed to read/write it.

### 2. Image

The cluster uses the official image `flink:2.3.1-java17` (`image.repository` / `image.tag`).
[image/Dockerfile](image/Dockerfile) adds the S3 plugin, the Prometheus reporter and the Kafka /
Avro connectors on top of it: build it and set its name in `image.*` when jobs need them.

Images to mirror (operator + cluster) and the jars the build downloads: [../../IMAGE.md](../../IMAGE.md).

### 3. Render and check

```sh
cd flink-system/helm
helm lint flink-cluster -f flink-cluster/values-prod.yaml
helm template flink-cluster ./flink-cluster -n flink-jobs -f flink-cluster/values-prod.yaml > /tmp/flink-cluster.yaml
kubectl apply --dry-run=server -f /tmp/flink-cluster.yaml -n flink-jobs
```

### 4. Install

```sh
helm upgrade --install flink-cluster ./flink-cluster \
  -n flink-jobs -f flink-cluster/values-prod.yaml
```

The release name is the `FlinkDeployment` name and is used in the checkpoint/savepoint paths
(`s3://flink/<release>/...`). Do not rename it later.

### 5. Verify

```sh
kubectl get flinkdeployment flink-cluster -n flink-jobs -w   # LIFECYCLE STATE = STABLE
kubectl get pods -n flink-jobs -o wide                       # JMs/TMs on different nodes
kubectl logs deploy/flink-cluster -n flink-jobs | grep -i leader

# Flink UI
kubectl port-forward svc/flink-cluster-rest 8081 -n flink-jobs

# SQL Gateway
kubectl port-forward svc/flink-cluster-sql-gateway 8083 -n flink-jobs
curl -s localhost:8083/v1/info
```

Smoke test: submit a small `INSERT` job through the gateway, then check that

- a checkpoint completes (UI → job → Checkpoints) and files appear under `s3://flink/flink-cluster/checkpoints`,
- HA works: delete the leader JobManager pod, the job keeps running from its last checkpoint,
- Prometheus has targets for the PodMonitor `flink-jobs/flink-cluster` (metric `flink_jobmanager_numRunningJobs`).

## Operations

| Task               | How                                                                                     |
| ------------------ | --------------------------------------------------------------------------------------- |
| Change config/size | Edit `values-prod.yaml` → `helm upgrade`. The operator restarts the cluster.            |
| New image          | Build a new tag → set `image.tag` → `helm upgrade`                                      |
| Before an upgrade  | Stop SQL jobs with a savepoint (`STOP JOB '<id>' WITH SAVEPOINT`), resume from it after |
| Scale TaskManagers | `taskManager.replicas` (standalone mode: fixed count, slots = replicas × slots)         |
| Uninstall          | `helm uninstall flink-cluster -n flink-jobs` (HA ConfigMaps and S3 data stay)           |

Note: SQL jobs submitted through the gateway are not managed by the operator. On a cluster
restart they recover from HA metadata only if HA is enabled; take savepoints before planned changes.
