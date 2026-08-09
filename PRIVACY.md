# Privacy and Data Boundaries

## Local-first operation

The trial is designed to run on the evaluator's own Docker host. The browser connects to a loopback-only address by default, and persistent trial data is stored in the local Docker volume named `grc_data`.

The trial does not require a cloud model for UI and rules-only evaluation. When AI is enabled, the evaluator explicitly selects the model endpoint and is responsible for that endpoint's access, logging, retention, training, residency, and privacy behavior.

## Data flow

| Data | Default destination | Controlled by |
|---|---|---|
| Trial records and settings | Local `grc_data` Docker volume | Evaluator |
| Browser requests | Local loopback application port | Evaluator |
| Model list discovery | Host Ollama tags endpoint | Evaluator |
| AI prompts and responses | Configured Ollama-compatible endpoint | Endpoint operator |
| Docker image and logs | Local Docker installation | Evaluator |

## Safe evaluation rules

- Use synthetic or sanitized records.
- Do not enter production credentials, secrets, regulated records, customer evidence, or privileged legal material.
- Do not configure a remote model endpoint until its data handling has been approved by your organization.
- Review Docker logs before sharing them; logs can contain filenames, validation errors, or evaluation content.
- Remove both the container and `grc_data` volume when the evaluation must be destroyed.

## Deleting evaluation data

```text
docker rm -f grc-simple
docker volume rm grc_data
docker image rm grc-simple-trial:1.3.2
```

The volume deletion command is permanent. Confirm that no required evaluation evidence remains before running it.
