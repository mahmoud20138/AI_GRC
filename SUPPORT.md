# Trial Support

## Supported scope

Evaluation support covers:

- release integrity and checksum verification;
- Docker image loading and container startup;
- Windows and Linux launcher behavior;
- loopback port selection and application health;
- rules-only mode;
- connectivity to an evaluator-managed Ollama endpoint;
- reproducible trial defects using synthetic data.

Production architecture, custom model tuning, identity-provider integration, enterprise backup, high availability, data migration, and regulatory interpretation require a separate engagement.

## Before opening a support request

1. Confirm the host meets the [`linux/amd64` requirements](README.md#requirements).
2. Verify the archive with `verify-release.ps1` or `verify-release.sh`.
3. Confirm Docker is running with `docker info`.
4. Run `docker ps -a --filter name=grc-simple`.
5. Collect only the last 80 redacted log lines with `docker logs --tail 80 grc-simple`.
6. Retry in rules-only mode to separate model connectivity from application startup.

## Open a request

Use the [Trial Support issue form](https://github.com/mahmoud20138/AI_GRC/issues/new?template=trial-support.yml). Do not paste secrets, production records, complete databases, confidential prompts, or proprietary evidence.

Security-sensitive reports belong in a [private security advisory](https://github.com/mahmoud20138/AI_GRC/security/advisories/new), not a public issue.
