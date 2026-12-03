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
- [x] ECR repo + CodeBuild project `coworking-build` (console), push webhook; build #1 succeeded, image `coworking:1.0.1`
- [ ] Cost review + approval, then EKS / deploy / CloudWatch
- [x] GitHub repo adebowalep/aws-eks-coworking-space-service
- [x] Screenshots 01, 02
- [ ] Screenshots 03-07, final zip
## AWS resources (us-east-1)
- ECR repository `coworking` (image 1.0.1)
- CodeBuild project `coworking-build` + role `codebuild-coworking-build-service-role` (inline policy `coworking-ecr-push`)
- GitHub OAuth connection held by CodeBuild
No EKS cluster.
## Next commands
`scripts/validate.sh`, then `DB_PASSWORD=... scripts/deploy-local.sh 1.0.0` once Docker is healthy.
