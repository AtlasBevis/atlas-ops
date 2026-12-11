# Airflow (Helm)

version: 1.22.0

## Pull chart

```sh
helm repo add apache-airflow https://airflow.apache.org
helm repo update
helm search repo apache-airflow/airflow
helm pull apache-airflow/airflow --version 1.22.0 --untar
```

## Images

```sh
docker pull apache/airflow:3.3.1
```
