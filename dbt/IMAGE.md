# Images: dbt

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values.yaml)

| Image | Used by |
| --- | --- |
| `bitnami/kubectl:1.30.2` | cleanup CronJob |

## Notes

- The chart does not render today: `cleanup-serviceaccount.yaml` reads `.Values.cleanup.serviceAccount.annotations` (missing in values) and `cleanup-cronjob.yaml` calls an undefined `dbt.cleanup.namespace` template.
- Bitnami moved its free versioned tags to `bitnamilegacy/*` (2025): check that `bitnami/kubectl:1.30.2` can still be pulled.
