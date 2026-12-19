# Images: gitlab-runner

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (`helm/`, values-prod.yaml)

Check: `cd helm && helm template x . -f values-prod.yaml | grep -E 'image|helper_image'`

| Image | Used by |
| --- | --- |
| `registry.gitlab.com/gitlab-org/gitlab-runner:alpine-v19.1.1` | runner |
| `registry.gitlab.com/gitlab-org/gitlab-runner/gitlab-runner-helper:x86_64-v19.1.1` | helper container in every job pod |
| `alpine:3.23` | default job image (`image =` in runner config; prod: `dockerhub.company.com.vn/alpine:3.23`) |

## Built here

| Image | FROM | File |
| --- | --- | --- |
| CI tool image | `moby/buildkit:v0.30.0, python:3.12.13-slim` | `Dockerfile` |
