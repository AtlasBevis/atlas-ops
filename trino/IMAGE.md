# Images: trino

Images to pull and push to the internal registry. Checked on 2026-12-19 from the rendered charts / compose files.
How to mirror: [../IMAGE.md](../IMAGE.md).

## Helm (values-prod.yaml)

| Image | Used by |
| --- | --- |
| `trinodb/trino:484` | coordinator, workers |
| `alpine/kubectl:1.37.1` | graceful shutdown / hook |

## Notes

- values-prod.yaml does not render today: `worker.terminationGracePeriodSeconds` must be at least 2 × `gracePeriodSeconds`. The list above was taken with a large value set.
