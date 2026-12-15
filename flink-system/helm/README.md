# Apache Flink (Flink Kubernetes Operator)

Triển khai Apache Flink trên Kubernetes bằng **Flink Kubernetes Operator**. Operator quản lý vòng đời job qua 2 CRD chính:

- `FlinkDeployment`: một Flink cluster (Application mode hoặc Session mode).
- `FlinkSessionJob`: job chạy trên một Session cluster có sẵn.

## Yêu cầu

- Kubernetes >= 1.25, `kubectl`, `helm` >= 3
- **cert-manager** (operator dùng webhook TLS) — xem [cert-manager](../../cert-manager/README.md)
- Storage cho checkpoint/savepoint: S3/MinIO, HDFS hoặc PVC (Longhorn/Rook)

## Cài đặt

1. Cài cert-manager (nếu chưa có)

```sh
kubectl get pods -n cert-manager
```

2. Add chart repo (thay `<VERSION>` bằng phiên bản operator, ví dụ `1.13.0`)

```sh
helm repo add flink-operator-repo https://downloads.apache.org/flink/flink-kubernetes-operator-<VERSION>/
helm repo update
```

3. Install

```sh
helm install flink-kubernetes-operator flink-operator-repo/flink-kubernetes-operator \
  --namespace flink-system --create-namespace \
  --set watchNamespaces="{flink-jobs}"
```

hoặc pull chart về để quản lý bằng GitOps (ArgoCD):

```sh
helm pull flink-operator-repo/flink-kubernetes-operator --untar
```

4. Kiểm tra

```sh
kubectl get pods -n flink-system
kubectl get crd | grep flink
```

## Chuẩn bị namespace chạy job

```sh
kubectl create namespace flink-jobs
```

Operator tự tạo ServiceAccount `flink` trong các namespace được `watchNamespaces`. Nếu không, tạo thủ công:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: flink
  namespace: flink-jobs
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: flink-edit
  namespace: flink-jobs
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: edit
subjects:
  - kind: ServiceAccount
    name: flink
    namespace: flink-jobs
```

## Ví dụ

### 1. FlinkDeployment (Application mode)

```yaml
apiVersion: flink.apache.org/v1beta1
kind: FlinkDeployment
metadata:
  name: basic-example
  namespace: flink-jobs
spec:
  image: flink:1.20
  flinkVersion: v1_20
  serviceAccount: flink
  flinkConfiguration:
    taskmanager.numberOfTaskSlots: "2"
    state.checkpoints.dir: s3://flink/checkpoints
    state.savepoints.dir: s3://flink/savepoints
    execution.checkpointing.interval: "60s"
    high-availability.type: kubernetes
    high-availability.storageDir: s3://flink/ha
  jobManager:
    resource:
      memory: "2048m"
      cpu: 1
  taskManager:
    resource:
      memory: "2048m"
      cpu: 1
  job:
    jarURI: local:///opt/flink/examples/streaming/StateMachineExample.jar
    parallelism: 2
    upgradeMode: savepoint
```

### 2. Session cluster + FlinkSessionJob

```yaml
apiVersion: flink.apache.org/v1beta1
kind: FlinkDeployment
metadata:
  name: session-cluster
  namespace: flink-jobs
spec:
  image: flink:1.20
  flinkVersion: v1_20
  serviceAccount: flink
  jobManager:
    resource: { memory: "2048m", cpu: 1 }
  taskManager:
    resource: { memory: "2048m", cpu: 1 }
---
apiVersion: flink.apache.org/v1beta1
kind: FlinkSessionJob
metadata:
  name: session-job
  namespace: flink-jobs
spec:
  deploymentName: session-cluster
  job:
    jarURI: https://repo1.maven.org/maven2/org/apache/flink/flink-examples-streaming_2.12/1.16.1/flink-examples-streaming_2.12-1.16.1-TopSpeedWindowing.jar
    parallelism: 2
    upgradeMode: stateless
```

### 3. Theo dõi & truy cập UI

```sh
kubectl get flinkdeployment -n flink-jobs
kubectl logs -f deploy/basic-example -n flink-jobs
kubectl port-forward svc/basic-example-rest 8081 -n flink-jobs
# mở http://localhost:8081
```

### 4. Kết nối S3/MinIO

Bật plugin S3 qua biến môi trường trong `podTemplate`:

```yaml
spec:
  podTemplate:
    spec:
      containers:
        - name: flink-main-container
          env:
            - name: ENABLE_BUILT_IN_PLUGINS
              value: flink-s3-fs-presto-1.20.0.jar
  flinkConfiguration:
    s3.endpoint: http://minio.minio.svc:9000
    s3.path.style.access: "true"
    s3.access-key: <ACCESS_KEY> # nên dùng Secret / Vault
    s3.secret-key: <SECRET_KEY>
```

## Custom image

Build image chứa job jar + connector (Kafka, Iceberg...) — xem [../docker/Dockerfile](../docker/Dockerfile):

```dockerfile
FROM flink:1.20
RUN mkdir -p /opt/flink/usrlib
COPY target/my-job.jar /opt/flink/usrlib/my-job.jar
# connector, ví dụ Kafka
# ADD https://repo1.maven.org/maven2/org/apache/flink/flink-sql-connector-kafka/<ver>/flink-sql-connector-kafka-<ver>.jar /opt/flink/lib/
```

Dùng trong spec: `jarURI: local:///opt/flink/usrlib/my-job.jar`.

## Vận hành

| Tác vụ            | Cách làm                                                                   |
| ----------------- | -------------------------------------------------------------------------- |
| Upgrade job       | Sửa spec (image/jar) → operator tự savepoint & redeploy theo `upgradeMode` |
| Suspend job       | `spec.job.state: suspended`                                                |
| Trigger savepoint | Tăng `spec.job.savepointTriggerNonce`                                      |
| Xoá               | `kubectl delete flinkdeployment <name> -n flink-jobs`                      |
| Gỡ operator       | `helm uninstall flink-kubernetes-operator -n flink-system`                 |

## References

- [Apache Flink - Official](https://flink.apache.org/)
- [Flink Docs (stable)](https://nightlies.apache.org/flink/flink-docs-stable/)
- [Flink Kubernetes Operator Docs](https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/)
- [Install K8s Operator - Quick Start](https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/docs/try-flink-kubernetes-operator/quick-start/)
- [Helm installation](https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/docs/operations/helm/)
- [Custom Resource overview](https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/docs/custom-resource/overview/)
- [CRD reference](https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/docs/custom-resource/reference/)
- [Job management (upgradeMode, savepoint)](https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/docs/custom-resource/job-management/)
- [Examples - GitHub](https://github.com/apache/flink-kubernetes-operator/tree/main/examples)
- [GitHub - flink-kubernetes-operator](https://github.com/apache/flink-kubernetes-operator)
- [Flink Docker image](https://hub.docker.com/_/flink)
- [Flink connectors (Kafka)](https://nightlies.apache.org/flink/flink-docs-stable/docs/connectors/datastream/kafka/)
- [Flink S3 filesystem](https://nightlies.apache.org/flink/flink-docs-stable/docs/deployment/filesystems/s3/)
