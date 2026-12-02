# Security
- No credentials in Git: `.gitignore` covers `.env*`, keys, kubeconfig; `scripts/validate.sh` greps for AWS key patterns.
- DB password: only in a Kubernetes Secret created from an environment variable at deploy time; `secret.example.yaml` holds `REPLACE_ME`.
- The Udacity text suggests an AdministratorAccess IAM user. Not done: Cloud Lab temporary credentials are used; CodeBuild gets an ECR-push-only role.
- Container runs as non-root UID 10001. PostgreSQL is ClusterIP only.
- Per Udacity rules, no personal information (email, name) in AWS resource names or tags.
- Note: course pages display example access keys; they are not used and must never be copied into the repo.
