# shared helpers (sourced)
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REGION="${AWS_REGION:-us-east-1}"
CLUSTER_NAME="${CLUSTER_NAME:-coworking-cluster}"
ECR_REPO="${ECR_REPO:-coworking}"
CB_PROJECT="${CB_PROJECT:-coworking-build}"
die() { echo "ERROR: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null || die "missing tool: $1"; }
# Never let a local script touch the wrong cluster.
require_context() { # $1 = substring the current kubectl context must contain
  local ctx; ctx="$(kubectl config current-context)"
  [[ "$ctx" == *"$1"* ]] || die "kubectl context is '$ctx', expected one containing '$1'"
}
