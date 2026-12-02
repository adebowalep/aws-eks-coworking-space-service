#!/usr/bin/env bash
# Build the analytics image locally. Usage: scripts/build-local.sh [TAG]   (default: VERSION.0)
source "$(dirname "$0")/lib.sh"; need docker
TAG="${1:-$(tr -d '[:space:]' < "$ROOT/VERSION").0}"
[[ "$TAG" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "tag must be MAJOR.MINOR.PATCH"
docker build -t "coworking:$TAG" "$ROOT/analytics"
echo "built coworking:$TAG"
