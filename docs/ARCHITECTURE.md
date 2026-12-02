# Architecture

See `diagrams/architecture.mmd` (render with `npx @mermaid-js/mermaid-cli -i diagrams/architecture.mmd -o diagrams/architecture.svg`; SVG/PNG are not committed until rendered).

| Component | Choice | Why |
|---|---|---|
| App server | gunicorn, 1 worker, 4 threads | APScheduler starts at import; more workers would duplicate the 30 s job |
| Image | `python:3.12-slim-bookworm` | newest Python with wheels for pinned psycopg2-binary 2.9.9 |
| Database | `postgres:16` Deployment + 1 Gi PVC | simple, matches rubric; `Recreate` strategy protects the single-writer volume |
| DB access | ClusterIP `postgresql-service` | never exposed publicly |
| API exposure | `LoadBalancer` on EKS, `NodePort` on Minikube | rubric requirement / local equivalent |
| Config | ConfigMap + separate Secret | rubric requirement; password created at deploy time |

## Starter-code issues found and fixed
| Issue | Fix |
|---|---|
| ConfigMap used `DB_USER`; app reads `DB_USERNAME` | renamed |
| Connection URL built by f-string (breaks on `@ : / #` in password) | `sqlalchemy.engine.URL.create` (verified with a special-character password) |
| `python app.py` (Flask dev server) | gunicorn; `gunicorn` added to requirements |
| `postgres:latest`, `hostPath` PV + `gp2` PVC from course text | pinned `postgres:16`; dynamic EBS PVC, no static PV |
| Placeholders in all manifests | filled; image URI substituted at deploy time |
| Stale pooled connections after DB restart | `pool_pre_ping` |
