# Images

Each system lists the upstream images it needs in its own `IMAGE.md`. Read it before mirroring
images to the internal registry (prod nodes may not reach Docker Hub / quay.io / ghcr.io).

| System                | File                                                             |
| --------------------- | ---------------------------------------------------------------- |
| airflow               | [airflow/IMAGE.md](airflow/IMAGE.md)                             |
| argocd                | [argocd/IMAGE.md](argocd/IMAGE.md)                               |
| builder               | [builder/IMAGE.md](builder/IMAGE.md)                             |
| cert-manager          | [cert-manager/IMAGE.md](cert-manager/IMAGE.md)                   |
| dbt                   | [dbt/IMAGE.md](dbt/IMAGE.md)                                     |
| debezium              | [debezium/IMAGE.md](debezium/IMAGE.md)                           |
| dockerfiles           | [dockerfiles/IMAGE.md](dockerfiles/IMAGE.md)                     |
| elk-stack             | [elk-stack/IMAGE.md](elk-stack/IMAGE.md)                         |
| envoy-gateway         | [envoy-gateway/IMAGE.md](envoy-gateway/IMAGE.md)                 |
| flink-system          | [flink-system/IMAGE.md](flink-system/IMAGE.md)                   |
| fluent-bit            | [fluent-bit/IMAGE.md](fluent-bit/IMAGE.md)                       |
| gitlab-runner         | [gitlab-runner/IMAGE.md](gitlab-runner/IMAGE.md)                 |
| ingress-controller    | [ingress-controller/IMAGE.md](ingress-controller/IMAGE.md)       |
| k8s                   | [k8s/IMAGE.md](k8s/IMAGE.md)                                     |
| kafka-cluster         | [kafka-cluster/IMAGE.md](kafka-cluster/IMAGE.md)                 |
| kafka-connect         | [kafka-connect/IMAGE.md](kafka-connect/IMAGE.md)                 |
| kafka-schema-registry | [kafka-schema-registry/IMAGE.md](kafka-schema-registry/IMAGE.md) |
| kafka-system          | [kafka-system/IMAGE.md](kafka-system/IMAGE.md)                   |
| kafka-ui              | [kafka-ui/IMAGE.md](kafka-ui/IMAGE.md)                           |
| loki                  | [loki/IMAGE.md](loki/IMAGE.md)                                   |
| longhorn-system       | [longhorn-system/IMAGE.md](longhorn-system/IMAGE.md)             |
| metallb-system        | [metallb-system/IMAGE.md](metallb-system/IMAGE.md)               |
| monitoring            | [monitoring/IMAGE.md](monitoring/IMAGE.md)                       |
| nginx                 | [nginx/IMAGE.md](nginx/IMAGE.md)                                 |
| openmetadata          | [openmetadata/IMAGE.md](openmetadata/IMAGE.md)                   |
| opensearch-system     | [opensearch-system/IMAGE.md](opensearch-system/IMAGE.md)         |
| postgres              | [postgres/IMAGE.md](postgres/IMAGE.md)                           |
| rabbitmq              | [rabbitmq/IMAGE.md](rabbitmq/IMAGE.md)                           |
| redis                 | [redis/IMAGE.md](redis/IMAGE.md)                                 |
| rook-system           | [rook-system/IMAGE.md](rook-system/IMAGE.md)                     |
| spark-system          | [spark-system/IMAGE.md](spark-system/IMAGE.md)                   |
| trino                 | [trino/IMAGE.md](trino/IMAGE.md)                                 |
| vault-system          | [vault-system/IMAGE.md](vault-system/IMAGE.md)                   |
| vite                  | [vite/IMAGE.md](vite/IMAGE.md)                                   |

No images: `gateway-api`, `gitops`, `iceberg`, `grpc`, `oracle` (docs only).

## Mirror

Copy with all platforms and the same digest (needed for images pinned by `@sha256`):

```sh
REGISTRY=<your-registry>   # e.g. harbor.example.com/infra

# crane (go-containerregistry) or skopeo
crane copy quay.io/jetstack/cert-manager-controller:v1.21.0 $REGISTRY/cert-manager-controller:v1.21.0
skopeo copy --all docker://quay.io/jetstack/cert-manager-controller:v1.21.0 docker://$REGISTRY/cert-manager-controller:v1.21.0
```

With docker only (one platform, the digest changes):

```sh
for img in <image> <image> ...; do
  docker pull $img
  docker tag  $img $REGISTRY/${img##*/}
  docker push $REGISTRY/${img##*/}
done
```

Then set the registry in the system's `values-prod.yaml` (`image.repository`, `image.registry` or
`global.imageRegistry`, depending on the chart) and `imagePullSecrets` if the registry is private.

## Keep it up to date

After a chart or version bump, render again and update the system's `IMAGE.md`:

```sh
helm template x <chart-dir> -f <chart-dir>/values-prod.yaml | grep -E 'image:|[a-z0-9.-]+/[a-z0-9._/-]+:[A-Za-z0-9._-]+' | sort -u
```
