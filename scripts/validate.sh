#!/usr/bin/env bash
# Non-billable checks: unit/static tests, README limit, secret scan, optional kubectl dry-run.
source "$(dirname "$0")/lib.sh"; cd "$ROOT"
PY=python3; [[ -x .venv/bin/python ]] && PY=.venv/bin/python || echo "NOTE: no .venv; run scripts/setup-local.sh first"
[[ -n "${DB_USERNAME:-}" ]] || echo "NOTE: DB_USERNAME unset, so the 6 database tests will be skipped (not passed)"
PYTHONDONTWRITEBYTECODE=1 $PY -m pytest -q -p no:cacheprovider tests
$PY scripts/check_readme.py README.md
echo "-- secret scan"
if grep -rIE --exclude-dir=.git --exclude-dir=evidence --exclude-dir=.venv --exclude=check_readme.py --exclude=validate.sh \
     -e 'AKIA[0-9A-Z]{16}' -e 'ASIA[0-9A-Z]{16}' -e 'aws_secret_access_key' -e 'BEGIN (RSA|OPENSSH) PRIVATE KEY' . ; then
  die "possible secret found"; else echo "none found"; fi
if command -v kubectl >/dev/null && kubectl cluster-info --request-timeout=3s >/dev/null 2>&1; then
  echo "-- client-side manifest validation"
  for d in deployment deployment-local; do kubectl apply --dry-run=client --validate=false -f "$d" >/dev/null && echo "$d OK"; done
fi
echo "ALL CHECKS PASSED"
