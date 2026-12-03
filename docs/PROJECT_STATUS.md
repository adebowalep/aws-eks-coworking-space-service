# Project status (no secrets here) - complete as of 2026-12-03

## Done
- [x] Starter fixes, local PostgreSQL + app + Docker image verified
- [x] ECR + CodeBuild with GitHub push webhook; images 1.0.1 and 1.0.2
- [x] EKS deployment, PostgreSQL, API behind load balancer, CloudWatch Container Insights
- [x] Screenshots 01-07 in `evidence/screenshots/`
- [x] EKS cluster and its billable resources deleted and verified (`evidence/verification/`)

## Not done
- [ ] Minikube deployment was never run (disk space); `scripts/deploy-local.sh` is untested
- [ ] Commit and push of the final evidence/docs (owner does this)

## AWS resources remaining (us-east-1)
- ECR repository `coworking` (images 1.0.1, 1.0.2; storage costs cents per month)
- CodeBuild project `coworking-build`, its log group, role `codebuild-coworking-build-service-role`; bills only when a push triggers a build
- IAM role `coworking-codebuild-role` (unused leftover, free)
- CloudShell home directory (free)
- GitHub OAuth connection held by CodeBuild

## Rebuild the cluster
See `docs/DEPLOYMENT.md`, section "What was actually run".
