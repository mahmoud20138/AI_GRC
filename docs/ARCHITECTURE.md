# Architecture and Trust Boundaries

## Release architecture

```mermaid
flowchart LR
    subgraph Private["Private development boundary"]
        S["Application source and tests"]
        B["Controlled release build"]
        S --> B
    end

    subgraph Public["Public GitHub portal"]
        D["Customer documentation"]
        L["Launch and verification scripts"]
        M["Manifest and checksums"]
        C["Source and secret policy gate"]
    end

    subgraph Runtime["Evaluator-controlled PC"]
        A["Source-free Docker image"]
        U["Loopback browser UI"]
        V["grc_data Docker volume"]
        O["Optional Ollama endpoint"]
        A --> U
        A --> V
        A -. evaluator enables .-> O
    end

    B -->|"GitHub Release asset"| A
    M -->|"SHA-256 and image digest"| A
    L --> A
    C --> D
    C --> L
    C --> M
```

The private source repository and public portal do not share Git history. The public repository is built through an explicit release-material boundary and contains no application source.

## Runtime controls

| Boundary | Control | Purpose |
|---|---|---|
| Network | `127.0.0.1:<port>:8000` | Avoid default LAN exposure |
| Identity | Non-root image user | Reduce container privilege |
| Filesystem | Read-only root plus bounded `/tmp` | Limit runtime modification |
| Linux privileges | Drop all capabilities | Reduce kernel attack surface |
| Process | `--init` and `--pids-limit=256` | Reap processes and limit forks |
| Persistence | Named volume at `/data` | Separate data from immutable image |
| Models | Explicit endpoint and model variables | Keep model choice under evaluator control |

## Model connectivity

The application supports rules-only mode and an Ollama-compatible API. Model discovery reads model metadata only. It does not prove the model is safe, approved, accurate, private, or suitable for a regulatory decision. The evaluator owns model governance and must review the selected endpoint.

## Security limitations

- Docker isolation is not a substitute for a hardened host.
- Loopback binding protects against unintended network exposure but not malicious local users or software.
- Compiled Python packaging raises the effort required to inspect source but is not equivalent to hardware-backed code protection.
- The trial has not been represented as a production high-availability or multi-tenant deployment.
- The evaluator must apply its own identity, endpoint, logging, data classification, retention, and incident-response controls.
