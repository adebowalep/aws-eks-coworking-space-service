# Deployment

## Local (no cost)
```bash
scripts/setup-local.sh && source .venv/bin/activate
DB_PASSWORD='...' scripts/deploy-local.sh 1.0.0      # dedicated minikube profile "coworking-local"
minikube -p coworking-local service coworking --url
```
New image => new tag (`scripts/build-local.sh 1.0.1`, edit tag) rather than deleting pods under an unchanged tag.

## AWS (billable; needs approval, see COSTS.md)
1. `aws sts get-caller-identity` and confirm region `us-east-1`.
2. ECR repo (immutable tags): `aws ecr create-repository --repository-name coworking --image-tag-mutability IMMUTABLE`.
3. CodeBuild project `coworking-build`: GitHub source, **webhook on push to main** (Cloud Lab: may require connecting GitHub via console), privileged mode, env `AWS_DEFAULT_REGION=us-east-1`, `IMAGE_REPO_NAME=coworking`; role needs ECR push (`ecr:GetAuthorizationToken` plus `BatchCheckLayerAvailability`, `InitiateLayerUpload`, `UploadLayerPart`, `CompleteLayerUpload`, `PutImage`, `DescribeImages` on the repo) and CloudWatch Logs.
4. Cluster: `eksctl create cluster --name coworking-cluster --region us-east-1 --nodegroup-name n1 --node-type t3.medium --nodes 1` (choose a Kubernetes version currently in *standard* support; extended support costs more). Confirm `kubectl get storageclass` and that the EBS CSI driver add-on is installed (needed for PVC provisioning on current EKS).
5. Node role must pull from ECR (eksctl default `AmazonEC2ContainerRegistryReadOnly`).
6. `CONFIRM_BILLABLE=yes DB_PASSWORD=... scripts/deploy-aws.sh <tag>`.
7. Container Insights: `aws eks create-addon --cluster-name coworking-cluster --addon-name amazon-cloudwatch-observability` (node role needs `CloudWatchAgentServerPolicy`). Set retention: `aws logs put-retention-policy --log-group-name <group> --retention-in-days 3`.
8. `scripts/verify-aws.sh`, take screenshots, `scripts/collect-evidence.sh`, then `scripts/cleanup-aws.sh`.

## Resuming after a workspace reset
1. Re-clone from GitHub; add an SSH key to GitHub (workspace resets drop it).
2. Refresh Cloud Lab credentials from the course "Cloud Resources" tab; `aws sts get-caller-identity`.
3. `aws eks update-kubeconfig --region us-east-1 --name coworking-cluster`; `kubectl get nodes`.
4. Reinstall `psql`, Python deps (`scripts/setup-local.sh`).
5. Port-forward if needed: `kubectl port-forward svc/postgresql-service 5433:5432 &`.
6. Read `docs/PROJECT_STATUS.md` and continue at the first unchecked item.

## What was actually run (2026-12-03, AWS CloudShell)
- `eksctl create cluster --name coworking-cluster --region us-east-1 --version 1.36 --nodegroup-name my-nodes --node-type t3.medium --nodes 1 --nodes-min 1 --nodes-max 2 --managed --vpc-nat-mode Disable` (about 18 minutes; no NAT gateway).
- Attached `AmazonEBSCSIDriverPolicy` and `CloudWatchAgentServerPolicy` to the node role, then added `aws-ebs-csi-driver` and `amazon-cloudwatch-observability`.
- Seeded without local `psql`: `kubectl exec -i deploy/postgresql -- sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < db/<file>.sql`.
- Before `eksctl delete cluster`, delete the app and PVC and **detach the two policies**, or the node-role stack cannot be deleted.
