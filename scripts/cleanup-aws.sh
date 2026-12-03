#!/usr/bin/env bash
# Deletes ONLY project-owned resources, after you type the cluster name to confirm.
# Take all screenshots first. Usage: scripts/cleanup-aws.sh
source "$(dirname "$0")/lib.sh"; need aws; need kubectl; need eksctl
echo "Will delete: LB service + PVC in cluster '$CLUSTER_NAME', the cluster, CodeBuild '$CB_PROJECT', ECR repo '$ECR_REPO', log groups /aws/containerinsights/$CLUSTER_NAME/*"
read -r -p "Type the cluster name to confirm: " ans; [[ "$ans" == "$CLUSTER_NAME" ]] || die "aborted"
require_context "$CLUSTER_NAME"
kubectl delete -f "$ROOT/deployment/coworking.yaml" --ignore-not-found       # releases the ELB first
kubectl delete -f "$ROOT/deployment/postgresql-deployment.yaml" -f "$ROOT/deployment/postgresql-pvc.yaml" --ignore-not-found
ROLE=$(aws eks describe-nodegroup --cluster-name "$CLUSTER_NAME" --region "$REGION" --nodegroup-name "${NODEGROUP:-my-nodes}" --query nodegroup.nodeRole --output text | awk -F/ '{print $NF}')
for p in service-role/AmazonEBSCSIDriverPolicy CloudWatchAgentServerPolicy; do aws iam detach-role-policy --role-name "$ROLE" --policy-arn "arn:aws:iam::aws:policy/$p" || true; done
eksctl delete cluster --name "$CLUSTER_NAME" --region "$REGION" --wait
aws codebuild delete-project --name "$CB_PROJECT" --region "$REGION" || true
aws ecr delete-repository --repository-name "$ECR_REPO" --region "$REGION" --force || true
for g in $(aws logs describe-log-groups --region "$REGION" --log-group-name-prefix "/aws/containerinsights/$CLUSTER_NAME" --query 'logGroups[].logGroupName' --output text); do
  aws logs delete-log-group --log-group-name "$g" --region "$REGION"; done
echo "== verification"
aws eks list-clusters --region "$REGION" --query 'clusters' --output text
aws ecr describe-repositories --region "$REGION" --repository-names "$ECR_REPO" 2>&1 | tail -1
aws ec2 describe-volumes --region "$REGION" --filters Name=tag-key,Values="kubernetes.io/cluster/$CLUSTER_NAME" --query 'Volumes[].VolumeId' --output text
