# Troubleshooting
| Symptom | Check |
|---|---|
| Pod `0/1` | `kubectl describe pod`, `kubectl logs`; readiness hits the DB, so check PostgreSQL + tables |
| `ImagePullBackOff` | image URI/tag exists in ECR; node role has ECR read; architecture is x86_64 |
| `KeyError: DB_USERNAME` | ConfigMap must define `DB_USERNAME` (not `DB_USER`) |
| `relation "tokens" does not exist` | seed scripts not run: `scripts/seed-database.sh` |
| PVC `Pending` | `kubectl get storageclass`; EBS CSI add-on installed; `kubectl describe pvc` |
| No CloudWatch logs | add-on `amazon-cloudwatch-observability` active; node role has `CloudWatchAgentServerPolicy`; log group name may differ from `/aws/containerinsights/<cluster>/application` |
| CodeBuild push denied | role ECR permissions; privileged mode on; repo name/region env vars |
| Docker hangs on macOS | check free disk space; Docker Desktop's VM stalls when the disk is full |
