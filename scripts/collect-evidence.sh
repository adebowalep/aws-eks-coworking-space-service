#!/usr/bin/env bash
# Saves kubectl output used for the rubric screenshots as text (AWS console shots must be taken manually).
source "$(dirname "$0")/lib.sh"; need kubectl
OUT="$ROOT/evidence/verification"; mkdir -p "$OUT"
kubectl get svc                              | tee "$OUT/03-kubectl-get-svc.txt"
kubectl get pods                             | tee "$OUT/04-kubectl-get-pods.txt"
kubectl describe svc postgresql-service      | tee "$OUT/05-postgresql-service.txt"
kubectl describe deployment coworking        | tee "$OUT/06-coworking-deployment.txt"
