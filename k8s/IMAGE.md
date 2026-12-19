# Images: k8s

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Debug tools

| Image          | Used by                                                                            |
| -------------- | ---------------------------------------------------------------------------------- |
| `ubuntu:22.04` | `node-debug` (`kubectl debug node`, prod: `dockerhub.company.com.vn/ubuntu:22.04`) |
| `tool:v2`      | `tool-debug.yaml` (built from ../dockerfiles/debian/tool)                          |
