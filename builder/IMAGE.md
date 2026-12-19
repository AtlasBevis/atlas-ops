# Images: builder

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values.yaml)

Check: `helm template x . | grep image:`

| Image | Used by |
| --- | --- |
| `moby/buildkit:v0.30.0` | buildkitd |
