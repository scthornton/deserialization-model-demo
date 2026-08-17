#!/bin/bash
#
# Prisma AIRS Model Security - private PyPI index resolver.
#
# The model-security-client SDK is NOT distributed on public PyPI. It lives on a
# per-tenant private index that is only reachable with a short-lived credential
# derived from your Strata Cloud Manager service account. This script exchanges
# the service account for an SCM access token, then asks the Model Security
# Management API for the tenant's PyPI index URL and prints it on stdout.
#
# The printed URL embeds a credential. Do not log it, do not commit it, and do
# not paste it into an issue. It is short lived; re-run this script when it
# expires.
#
# Usage:
#   export MODEL_SECURITY_CLIENT_ID=...
#   export MODEL_SECURITY_CLIENT_SECRET=...
#   export TSG_ID=...
#   ./get-pypi-url.sh
#
set -euo pipefail

: "${MODEL_SECURITY_CLIENT_ID:?Error: MODEL_SECURITY_CLIENT_ID not set}"
: "${MODEL_SECURITY_CLIENT_SECRET:?Error: MODEL_SECURITY_CLIENT_SECRET not set}"
: "${TSG_ID:?Error: TSG_ID not set}"

API_ENDPOINT="${MODEL_SECURITY_API_ENDPOINT:-https://api.sase.paloaltonetworks.com/aims}"
TOKEN_ENDPOINT="${MODEL_SECURITY_TOKEN_ENDPOINT:-https://auth.apps.paloaltonetworks.com/oauth2/access_token}"

# python3 is used instead of jq for JSON parsing so this script has no
# dependency beyond what the demo already requires.
PY="${PYTHON:-python3}"

TOKEN_RESPONSE=$(curl -sf -X POST "$TOKEN_ENDPOINT" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -u "$MODEL_SECURITY_CLIENT_ID:$MODEL_SECURITY_CLIENT_SECRET" \
  -d "grant_type=client_credentials&scope=tsg_id:$TSG_ID") || {
  echo "Error: failed to obtain an SCM access token." >&2
  echo "       Check MODEL_SECURITY_CLIENT_ID / MODEL_SECURITY_CLIENT_SECRET / TSG_ID." >&2
  exit 1
}

SCM_TOKEN=$(printf '%s' "$TOKEN_RESPONSE" | "$PY" -c \
  'import json,sys; print(json.load(sys.stdin).get("access_token") or "")') || true

if [[ -z "$SCM_TOKEN" ]]; then
  echo "Error: no access_token in the SCM token response." >&2
  exit 1
fi

PYPI_RESPONSE=$(curl -sf -X GET "$API_ENDPOINT/mgmt/v1/pypi/authenticate" \
  -H "Authorization: Bearer $SCM_TOKEN") || {
  echo "Error: failed to retrieve the private PyPI URL." >&2
  echo "       The service account needs the ai_ms_pypi_auth permission." >&2
  exit 1
}

PYPI_URL=$(printf '%s' "$PYPI_RESPONSE" | "$PY" -c \
  'import json,sys; print(json.load(sys.stdin).get("url") or "")') || true

if [[ -z "$PYPI_URL" ]]; then
  echo "Error: no url in the pypi/authenticate response." >&2
  exit 1
fi

printf '%s\n' "$PYPI_URL"
