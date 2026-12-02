#!/usr/bin/env bash
# Usage: scripts/test-api.sh http://127.0.0.1:5153   (or the ELB URL: http://<elb-dns>:5153)
source "$(dirname "$0")/lib.sh"; need curl
BASE="${1:?usage: test-api.sh <BASE_URL>}"; fail=0
for p in health_check readiness_check api/reports/daily_usage api/reports/user_visits; do
  code=$(curl -s -m 15 -o /tmp/cw_resp -w '%{http_code}' "$BASE/$p" || true)
  printf '%-28s HTTP %s  %s\n' "/$p" "$code" "$(head -c 70 /tmp/cw_resp)"
  [[ "$code" == 200 ]] || fail=1
done
exit $fail
