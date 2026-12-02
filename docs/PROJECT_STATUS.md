# Project status (no secrets here)

## Done
- [x] Starter inspected; config mismatches fixed (see ARCHITECTURE.md)
- [x] Seed scripts applied and verified (1000 users, 2500 tokens, 0 orphan FKs)
- [x] App run natively: /health_check, /readiness_check, both reports = HTTP 200; daily_usage matches course reference output
- [x] Dockerfile, .dockerignore, buildspec.yaml, manifests (AWS + local), scripts, tests (24 pass), README (13 sentences), docs
## Pending
- [x] Docker image coworking:1.0.0 built (164 MB), runs as appuser, 4 endpoints HTTP 200, scheduler logs, 0 errors (against native PostgreSQL)
- [ ] Minikube deployment (`scripts/deploy-local.sh`)
- [x] Cloud Lab credentials refreshed; account has no EKS clusters, ECR repos or CodeBuild projects
- [ ] Cost review + approval, then ECR / CodeBuild / EKS / deploy / CloudWatch
- [ ] GitHub repo (fork of udacity starter under adebowalep) + CodeBuild webhook
- [ ] Screenshots 01-07, final zip
## AWS resources created by this work (us-east-1)
- ECR repository `coworking` (immutable tags, empty)
- IAM role `coworking-codebuild-role` (ECR push + CodeBuild logs only; CLI `create-project` rejects it as 'Invalid service role' -> create the CodeBuild project in the console instead)
- GitHub fork: adebowalep/cd12355-microservices-aws-kubernetes-project-starter (project pushed to main)
No EKS cluster, no CodeBuild project yet.
## Next commands
`scripts/validate.sh`, then `DB_PASSWORD=... scripts/deploy-local.sh 1.0.0` once Docker is healthy.
