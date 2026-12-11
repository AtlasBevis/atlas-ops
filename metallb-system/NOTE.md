# Metal LB

## Pull chart

```sh
helm repo add metallb https://metallb.github.io/metallb
helm repo update
helm search repo metallb/metallb
helm pull metallb/metallb --version 0.16.1 --untar
```

## Images

1. (optional) pull image for private registry

```sh
# controller
docker pull quay.io/metallb/controller:v0.16.1

# speaker
docker pull quay.io/metallb/speaker:v0.16.1
```

## References

- [MetalLB](https://metallb.io/installation/)
