# Rubric compliance (honest status; PASS only when actually verified)

| ID | Requirement | Implementation | Verification | Evidence | Status | Outstanding |
|---|---|---|---|---|---|---|
| A1 | Image in ECR, semver tag, screenshot | `buildspec.yaml`, `VERSION` | console screenshot | `evidence/screenshots/02-ecr-images.png` | NOT TESTED | needs AWS creds + approval |
| A2 | CodeBuild builds+pushes, auto-triggered by GitHub push, screenshot | `buildspec.yaml` (pytest `test_buildspec.py` PASS) | push commit, observe build initiator | `01-codebuild-success.png` | NOT TESTED | no CodeBuild project, no GitHub repo/webhook yet |
| B1 | Functional k8s YAML: Deployment, Service, ConfigMap, separate Secret | `deployment/*.yaml` | `pytest tests/test_kubernetes.py` (24-test suite: PASS, static) | - | NOT TESTED | static checks pass; not yet applied to a cluster |
| B2 | `get svc`, `describe deployment`, `get pods` READY/Running | `deployment/coworking.yaml` | `scripts/collect-evidence.sh` | `03`,`04`,`06` | NOT TESTED | needs cluster |
| B3 | `describe svc <db service>` | `deployment/postgresql-service.yaml` | same | `05-postgresql-service.png` | NOT TESTED | needs cluster |
| C1 | README <= 20 sentences, well structured | `README.md` | `python3 scripts/check_readme.py` -> 13 | - | PASS | - |
| C2 | CloudWatch Container Insights logs screenshot | add-on step in `docs/DEPLOYMENT.md` | console | `07-cloudwatch-container-insights.png` | NOT TESTED | needs EKS |
| S1 | CPU/memory | requests 100m/128Mi, limits 500m/512Mi in manifests + README | manifest test | - | PASS (documented; real usage not measured) | measure with `kubectl top` after deploy |
| S2 | Instance type | README (t3.medium) | - | - | PASS (reasoned, allocatable memory not measured) | |
| S3 | Cost savings | README, `docs/COSTS.md` | - | - | PASS | |

Locally verified (host-native, not Docker): app against PostgreSQL 16-compatible seed data, all 4 endpoints HTTP 200, scheduler logging, special-character password; 24/24 pytest.
