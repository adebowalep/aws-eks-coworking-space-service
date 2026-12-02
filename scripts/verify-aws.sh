#!/usr/bin/env bash
# Read-only verification of the deployed system. Usage: scripts/verify-aws.sh
source "$(dirname "$0")/lib.sh"; need aws; need kubectl
aws sts get-caller-identity --query Arn --output text
require_context "$CLUSTER_NAME"
kubectl get nodes; kubectl get pods; kubectl get svc
HOST=$(kubectl get svc coworking -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
[[ -n "$HOST" ]] || die "LoadBalancer hostname not provisioned yet"
"$ROOT/scripts/test-api.sh" "http://$HOST:5153"
aws logs describe-log-groups --region "$REGION" --log-group-name-prefix "/aws/containerinsights/$CLUSTER_NAME" --query 'logGroups[].logGroupName' --output text
