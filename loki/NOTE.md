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

### References

- [Install](https://grafana.com/docs/loki/latest/setup/install/helm/)
