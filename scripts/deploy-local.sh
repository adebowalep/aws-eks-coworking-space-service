#!/usr/bin/env bash
# Deploy the full stack to a dedicated minikube profile ("coworking-local").
# Usage: DB_PASSWORD=... scripts/deploy-local.sh [TAG]
source "$(dirname "$0")/lib.sh"; need minikube; need kubectl; need docker
: "${DB_PASSWORD:?set DB_PASSWORD (not stored anywhere)}"
TAG="${1:-1.0.0}"; PROFILE=coworking-local
minikube start -p "$PROFILE" --driver=docker --cpus=2 --memory=2048
require_context "$PROFILE"
docker image inspect "coworking:$TAG" >/dev/null 2>&1 || "$ROOT/scripts/build-local.sh" "$TAG"
minikube -p "$PROFILE" image load "coworking:$TAG"
kubectl create secret generic coworking-db-secret --from-literal=DB_PASSWORD="$DB_PASSWORD" --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f "$ROOT/deployment-local/configmap.yaml" -f "$ROOT/deployment-local/postgresql-pvc.yaml" \
  -f "$ROOT/deployment-local/postgresql-deployment.yaml" -f "$ROOT/deployment-local/postgresql-service.yaml"
kubectl rollout status deployment/postgresql --timeout=180s
kubectl port-forward svc/postgresql-service 5433:5432 >/dev/null 2>&1 & PF=$!; sleep 4
DB_HOST=127.0.0.1 DB_PORT=5433 "$ROOT/scripts/seed-database.sh"; kill $PF
sed "s#image: coworking:.*#image: coworking:$TAG#" "$ROOT/deployment-local/coworking.yaml" | kubectl apply -f -
kubectl rollout status deployment/coworking --timeout=180s
kubectl get pods,svc
echo "Open the API with: minikube -p $PROFILE service coworking --url"
