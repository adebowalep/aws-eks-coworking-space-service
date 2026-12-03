# Rubric compliance (honest status; PASS only when actually verified)

| ID | Requirement | Implementation | Verification | Evidence | Status | Outstanding |
|---|---|---|---|---|---|---|
| A1 | Image in ECR, semver tag, screenshot | `buildspec.yaml`, `VERSION` | ECR console shows tag `1.0.1` (2026-12-03) | `evidence/screenshots/02-ecr-images.png` | PASS | - |
| A2 | CodeBuild builds+pushes, auto-triggered by GitHub push, screenshot | `buildspec.yaml` | build #1 Succeeded, initiator `GitHub-Hookshot`, commit `b71119f` | `evidence/screenshots/01-codebuild-success.png` | PASS | - |
| B1 | Functional k8s YAML: Deployment, Service, ConfigMap, separate Secret | `deployment/*.yaml` | applied to EKS 1.36 on 2026-12-03; pods 1/1 Running | `03`,`04`,`06` | PASS | `secret.example.yaml` is a placeholder template; the real Secret was created at deploy time |
| B2 | `get svc`, `describe deployment`, `get pods` READY/Running | `deployment/coworking.yaml` | CloudShell commands; all 4 API endpoints HTTP 200 via load balancer | `evidence/screenshots/03-kubectl-get-svc.png`, `04-kubectl-get-pods.png`, `06-coworking-deployment.png` | PASS | - |
| B3 | `describe svc <db service>` | `deployment/postgresql-service.yaml` | endpoint `:5432` present | `evidence/screenshots/05-postgresql-service.png` | PASS | - |
| C1 | README <= 20 sentences, well structured | `README.md` | `python3 scripts/check_readme.py` -> 13 | - | PASS | - |
| C2 | CloudWatch Container Insights logs screenshot | add-on `amazon-cloudwatch-observability` | log group `/aws/containerinsights/coworking-cluster/application`; health/readiness 200 and 30 s job; 0 error lines in pod log | `evidence/screenshots/07-cloudwatch-container-insights.png` | PASS | - |
| S1 | CPU/memory | requests 100m/128Mi, limits 500m/512Mi | `kubectl top pods`: coworking 1m / 62Mi, postgresql 17m / 36Mi (idle) | `evidence/verification/app-log-check-and-usage.png` | PASS | - |
| S2 | Instance type | README (t3.medium) | - | - | PASS (reasoned, allocatable memory not measured) | |
| S3 | Cost savings | README, `docs/COSTS.md` | - | - | PASS | |

Also verified locally: Docker image against PostgreSQL, 24/24 pytest with a database (18 pass + 6 skipped without one).
Note: the Udacity brief mentions forking the starter; this project is a standalone public repository that keeps the starter files and LICENSE.
