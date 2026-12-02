#!/usr/bin/env bash
# Deploy PostgreSQL + coworking to an EXISTING EKS cluster. Creates a billable LoadBalancer.
# Usage: CONFIRM_BILLABLE=yes DB_PASSWORD=... scripts/deploy-aws.sh <IMAGE_TAG>   e.g. 1.0.3
source "$(dirname "$0")/lib.sh"; need aws; need kubectl; need psql
[[ "${CONFIRM_BILLABLE:-}" == yes ]] || die "creates billable resources (EBS volume, load balancer). Set CONFIRM_BILLABLE=yes after approval."
: "${DB_PASSWORD:?set DB_PASSWORD}"; TAG="${1:?image tag required (MAJOR.MINOR.PATCH)}"
[[ "$TAG" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "tag must be MAJOR.MINOR.PATCH"
aws sts get-caller-identity --query Arn --output text >/dev/null
require_context "$CLUSTER_NAME"
ACCOUNT="$(aws sts get-caller-identity --query Account --output text)"
IMAGE="$ACCOUNT.dkr.ecr.$REGION.amazonaws.com/$ECR_REPO:$TAG"
aws ecr describe-images --region "$REGION" --repository-name "$ECR_REPO" --image-ids imageTag="$TAG" >/dev/null || die "$IMAGE not in ECR"
kubectl get storageclass
kubectl create secret generic coworking-db-secret --from-literal=DB_PASSWORD="$DB_PASSWORD" --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f "$ROOT/deployment/configmap.yaml" -f "$ROOT/deployment/postgresql-pvc.yaml" \
  -f "$ROOT/deployment/postgresql-deployment.yaml" -f "$ROOT/deployment/postgresql-service.yaml"
kubectl rollout status deployment/postgresql --timeout=300s
if ! kubectl exec deploy/postgresql -- sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -tAc "select to_regclass('"'"'public.tokens'"'"')"' | grep -q tokens; then
  kubectl port-forward svc/postgresql-service 5433:5432 >/dev/null 2>&1 & PF=$!; sleep 5
  DB_HOST=127.0.0.1 DB_PORT=5433 "$ROOT/scripts/seed-database.sh"; kill $PF
fi
sed "s#image: .*coworking:.*#image: $IMAGE#" "$ROOT/deployment/coworking.yaml" | kubectl apply -f -
kubectl rollout status deployment/coworking --timeout=300s
kubectl get pods,svc
