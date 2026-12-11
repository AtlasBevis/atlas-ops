# Spark Kubernetes Operator (Helm)

version: 1.8.0

## Pull chart

```sh
helm repo add spark https://apache.github.io/spark-kubernetes-operator
helm repo update
helm search repo spark/spark-kubernetes-operator
helm pull spark/spark-kubernetes-operator --version 1.8.0 --untar
```

## Images

```sh
docker pull apache/spark-kubernetes-operator:1.0.0
docker pull bitnamisecure/kubectl:latest
```
