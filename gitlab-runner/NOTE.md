# GitLab Runner (Helm)

version: 0.90.1

## Pull chart

```sh
helm repo add gitlab https://charts.gitlab.io
helm repo update
helm search repo gitlab/gitlab-runner
helm pull gitlab/gitlab-runner --version 0.90.1 --untar
```

## Images

```sh
docker pull registry.gitlab.com/gitlab-org/gitlab-runner:alpine-v19.1.1
docker pull registry.gitlab.com/gitlab-org/gitlab-runner/gitlab-runner-helper:x86_64-v19.1.1
```
