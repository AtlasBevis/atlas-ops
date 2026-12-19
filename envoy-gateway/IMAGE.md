# Images: envoy-gateway

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values-prod.yaml)

Check: `helm template x . -f values-prod.yaml | grep image:`

| Image | Used by |
| --- | --- |
| `docker.io/envoyproxy/gateway:v1.9.0` | envoy-gateway controller |
| `docker.io/envoyproxy/ratelimit:17b1956c` | rate limit service |
| `docker.io/envoyproxy/envoy:distroless-<ver>` | data plane (Envoy proxy pods). Tag is built into the gateway binary, not in the chart: read it after install with `kubectl get pods -n envoy-gateway-system -o jsonpath='{..image}'` |

## Notes

- values-prod.yaml sets `global.imageRegistry: dockerhub.company.com.vn`: it rewrites the registry of all three images, so mirror them as `dockerhub.company.com.vn/envoyproxy/{gateway,ratelimit,envoy}`.
