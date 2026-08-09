# Security Policy

## Supported version

| Version | Security updates |
|---|---|
| 1.3.x | Supported for the active evaluation release |
| Earlier versions | Not supported |

Only the latest published trial release is supported. Replace older trial containers and archives before reporting a defect.

## Report a vulnerability privately

Do not open a public issue for a suspected vulnerability, credential exposure, bypass technique, or customer-data incident.

Use the repository's [private security advisory form](https://github.com/mahmoud20138/AI_GRC/security/advisories/new). Include:

- affected version and image digest;
- host operating system and Docker version;
- a minimal reproduction using synthetic data;
- expected and observed behavior;
- impact assessment;
- redacted logs or screenshots.

Never submit passwords, access tokens, private keys, customer records, production databases, proprietary model prompts, or confidential evidence.

## Response process

Reports are acknowledged after they are received through the private channel. Triage priority is based on exploitability, data impact, required access, and whether the issue crosses the documented loopback and container trust boundaries. A remediation timeline is provided after reproduction and impact are confirmed.

## Security design summary

- Web access binds to `127.0.0.1` by default.
- The application runs as a non-root container user.
- The launcher requests a read-only root filesystem.
- Linux capabilities are dropped and `no-new-privileges` is enabled.
- Temporary files use a bounded `tmpfs` with `noexec` and `nosuid`.
- Persistent application data is isolated in the `grc_data` Docker volume.
- The public portal contains no private application source.

These controls reduce risk but do not replace host hardening, endpoint security, backup policy, identity controls, or a production security review.
