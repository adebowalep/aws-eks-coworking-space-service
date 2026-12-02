# CI/CD

Tag format: `<VERSION file MAJOR.MINOR>.<CODEBUILD_BUILD_NUMBER>` (e.g. `1.0.12`), validated against `^\d+\.\d+\.\d+$` in `buildspec.yaml`. Image labels carry the Git commit (`org.opencontainers.image.revision`), tying ECR image => commit => build. No `latest` tag; ECR repo should be immutable.
Release flow: edit -> push -> CodeBuild (build number increments) -> ECR -> `kubectl set image` / `deploy-aws.sh <tag>` -> `kubectl rollout status deployment/coworking` -> `verify-aws.sh` -> CloudWatch.
Continuous *deployment* to EKS is intentionally not automated (rubric only requires build+push; avoids extra IAM and cost).
Evidence of the automatic trigger: the CodeBuild build's "Source version / Initiator" shows `GitHub-Hookshot/...` rather than an IAM user.
