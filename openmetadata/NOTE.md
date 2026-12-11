# OpenMetadata

- version: 1.13.0
- redirect_uri: https://domain/callback

## Pull chart

```sh
helm repo add open-metadata https://helm.open-metadata.org
helm repo update
helm search repo open-metadata/openmetadata
helm pull open-metadata/openmetadata --version 1.13.0 --untar
```

## Images

 - docker.getcollate.io/openmetadata/omjob-operator:1.13.0
