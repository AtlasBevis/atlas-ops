# Flink Kubernetes Operator (Helm)

- Operator version: 1.16.1
- Flink version: 2.3.1

Check for newer releases: https://downloads.apache.org/flink/

## Versions — read this first

- Operator and Flink have **different version numbers**. `2.3.1` is Flink, not the operator.
  There is no `flink-kubernetes-operator-2.3.1`.
- `<OPERATOR-VERSION>` in the docs = latest operator release, e.g. `1.16.1`.
- Find it:
  - folders `flink-kubernetes-operator-x.y.z/` at https://downloads.apache.org/flink/
  - or the version under the Flink logo in the **stable** docs
  - or run:

    ```sh
    curl -s https://downloads.apache.org/flink/ | grep -o 'flink-kubernetes-operator-[0-9.]*' | sort -uV
    ```

- Old versions move to https://archive.apache.org/dist/flink/
- Each repo URL holds **one** version only. To change version, change the URL.
- Read the **stable** docs (`flink-kubernetes-operator-docs-stable`), not `docs-main`.
  `docs-main` is an unreleased `-SNAPSHOT` version and cannot be pulled.
- Supported Flink versions per operator: https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/docs/operations/compatibility/

| Part                  | Version  | Used in                                    |
| --------------------- | -------- | ------------------------------------------ |
| Operator (Helm chart) | `1.16.1` | `helm repo add` URL, `--version`           |
| Flink                 | `2.3.1`  | `image: flink:2.3.1`, `flinkVersion: v2_3` |

## Step 1 — Check requirements

```sh
kubectl version
helm version                          # helm 3 or newer
kubectl get pods -n cert-manager      # the operator webhook needs cert-manager
```

No cert-manager? Install it first: [../cert-manager/NOTE.md](../cert-manager/NOTE.md).
Or disable the webhook: add `--set webhook.create=false` in Step 4.

## Step 2 — Add repo and pull chart

```sh
helm repo add flink-operator-repo https://downloads.apache.org/flink/flink-kubernetes-operator-1.16.1/
helm repo update
helm search repo flink-operator-repo/flink-kubernetes-operator
helm pull flink-operator-repo/flink-kubernetes-operator --version 1.16.1 --untar -d helm/
```

## Step 3 — Images (only for a private registry)

Images to mirror (checked with `helm template . -f values-prod.yaml | grep image:`):

| Image                                              | Used by                                                                               |
| -------------------------------------------------- | ------------------------------------------------------------------------------------- |
| `ghcr.io/apache/flink-kubernetes-operator:1c895a3` | operator + webhook (same image). Tag is a commit hash from chart 1.16.1 `values.yaml` |
| `flink:2.3.1` (= `docker.io/library/flink:2.3.1`)  | Flink jobs (JobManager / TaskManager)                                                 |

Optional, pick the Java version you need: `flink:2.3.1-java17`, `flink:2.3.1-java21`.

```sh
REGISTRY=<your-registry>   # e.g. harbor.example.com/flink

docker pull ghcr.io/apache/flink-kubernetes-operator:1c895a3
docker pull flink:2.3.1

docker tag ghcr.io/apache/flink-kubernetes-operator:1c895a3 $REGISTRY/flink-kubernetes-operator:1c895a3
docker tag flink:2.3.1 $REGISTRY/flink:2.3.1

docker push $REGISTRY/flink-kubernetes-operator:1c895a3
docker push $REGISTRY/flink:2.3.1
```

Then point to the mirror:

- operator: in `values-prod.yaml` set `image.repository: <your-registry>/flink-kubernetes-operator`
  (and `imagePullSecrets` if the registry is private)
- jobs: in each `FlinkDeployment` set `spec.image: <your-registry>/flink:2.3.1`
  (or your custom image built `FROM` it)

## Step 4 — Install the operator

```sh
kubectl create namespace flink-jobs

helm install flink-kubernetes-operator ./helm/flink-kubernetes-operator \
  --namespace flink-system --create-namespace \
  --set watchNamespaces="{flink-jobs}"
```

For more settings: copy `values.yaml` to `values-custom.yaml` and add `-f values-custom.yaml`.

## Step 5 — Check the install

```sh
kubectl get pods -n flink-system
kubectl get crd | grep flink              # flinkdeployments, flinksessionjobs, ...
kubectl get sa flink -n flink-jobs        # service account for jobs, made by the chart
```

## Step 6 — Run a test job

Save as `basic.yaml`:

```yaml
apiVersion: flink.apache.org/v1beta1
kind: FlinkDeployment
metadata:
  name: basic-example
  namespace: flink-jobs
spec:
  image: flink:2.3.1
  flinkVersion: v2_3
  serviceAccount: flink
  flinkConfiguration:
    taskmanager.numberOfTaskSlots: "2"
  jobManager:
    resource: { memory: "2048m", cpu: 1 }
  taskManager:
    resource: { memory: "2048m", cpu: 1 }
  job:
    jarURI: local:///opt/flink/examples/streaming/StateMachineExample.jar
    parallelism: 2
    upgradeMode: stateless
```

```sh
kubectl apply -f basic.yaml
kubectl get flinkdeployment -n flink-jobs -w      # wait for JOB STATUS = RUNNING
kubectl port-forward svc/basic-example-rest 8081 -n flink-jobs
# open http://localhost:8081
```

More examples (Application/Session mode, S3, custom image): [helm/README.md](helm/README.md).

## Step 7 — Upgrade / Uninstall

```sh
# upgrade: helm does NOT update CRDs, apply them by hand first
kubectl replace -f helm/flink-kubernetes-operator/crds/
helm upgrade flink-kubernetes-operator ./helm/flink-kubernetes-operator -n flink-system -f values-custom.yaml

# uninstall: delete jobs first, then the operator
kubectl delete flinkdeployment --all -n flink-jobs
helm uninstall flink-kubernetes-operator -n flink-system
kubectl delete crd flinkdeployments.flink.apache.org flinksessionjobs.flink.apache.org
```

## References

- [Flink Kubernetes Operator Docs](https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/)
- [Quick Start](https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/docs/try-flink-kubernetes-operator/quick-start/)
- [Helm install and values](https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/docs/operations/helm/)
- [Upgrade operator (CRDs)](https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/docs/operations/upgrade/)
- [RBAC](https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/docs/operations/rbac/)
- [CRD reference](https://nightlies.apache.org/flink/flink-kubernetes-operator-docs-stable/docs/custom-resource/reference/)
- [Chart releases](https://downloads.apache.org/flink/)
- [Examples - GitHub](https://github.com/apache/flink-kubernetes-operator/tree/main/examples)
- [Flink Docker image](https://hub.docker.com/_/flink)
- [Apache Flink Docs](https://nightlies.apache.org/flink/flink-docs-stable/)
