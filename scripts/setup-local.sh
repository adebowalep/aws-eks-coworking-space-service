#!/usr/bin/env bash
# Create .venv with the app + test dependencies. Usage: scripts/setup-local.sh
# Uses --without-pip + "pip --python" because conda's ensurepip can fail.
source "$(dirname "$0")/lib.sh"; cd "$ROOT"
rm -rf .venv
python3 -m venv --without-pip .venv
python3 -m pip --python .venv/bin/python install -q -r analytics/requirements.txt -r tests/requirements.txt
echo "Ready. scripts/validate.sh will use .venv automatically."
echo "To run the app: source .venv/bin/activate; export DB_* (see .env.example); cd analytics && python app.py"
