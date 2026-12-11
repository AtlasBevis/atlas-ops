# Fluent Bit (Helm)

version: 0.58.0

## Pull chart

```sh
helm repo add fluent https://fluent.github.io/helm-charts
helm repo update
helm search repo fluent/fluent-bit
helm pull fluent/fluent-bit --version 0.58.0 --untar
```

## Images

```sh
docker pull cr.fluentbit.io/fluent/fluent-bit:5.1.0
```
