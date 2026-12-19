# Images: dockerfiles

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Base images

| Image | Used by |
| --- | --- |
| `alpine:3.23` | alpine/3.23 |
| `moby/buildkit:v0.30.0-rootless` | buildkit |
| `debian:bookworm-slim` | debian/bookworm, debian/tool, debian/oracle, golang |
| `bevisdev/oracle:12.2` | debian/oracle |
| `golang:1.25.5` | golang/1.25.5 |
| `maven:3.8.4-openjdk-17` | java/17 build |
| `eclipse-temurin:17-jre-alpine` | java/17 runtime |
| `node:20-alpine` | nextjs, react/vite |
| `nginxinc/nginx-unprivileged:alpine` | react/vite runtime |
| `oraclelinux:8` | oracle/12.2 |
| `python:3.12.13-slim` | python/3.12.13 |
| `python:3.15.3-slim-<debian>` | python/base (`PYTHON_VERSION`, `DEBIAN_RELEASE`) |
| `ghcr.io/astral-sh/uv:0.13.3` | python/base |
