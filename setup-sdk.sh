#!/bin/bash
#
# Prisma AIRS Model Security - demo environment setup.
#
# Creates a virtual environment, installs the public dependencies from PyPI, and
# installs the Palo Alto Networks model-security-client SDK from your tenant's
# PRIVATE PyPI index.
#
# Requires Python 3.11 or newer (model-security-client does not support 3.10).
#
set -euo pipefail

PRIVATE_PACKAGES=(model-security-client airs-schemas modelscan-pai)

echo "==========================================="
echo "Prisma AIRS pickle demo - environment setup"
echo "==========================================="
echo

# ---------------------------------------------------------------------------
# Credentials
# ---------------------------------------------------------------------------
if [ -f ".env" ]; then
  echo "Loading credentials from .env..."
  set -a
  # shellcheck disable=SC1091
  . ./.env
  set +a
fi

MISSING=()
for v in MODEL_SECURITY_CLIENT_ID MODEL_SECURITY_CLIENT_SECRET TSG_ID; do
  [ -z "${!v:-}" ] && MISSING+=("$v")
done
if [ ${#MISSING[@]} -gt 0 ]; then
  echo "Error: missing credentials: ${MISSING[*]}"
  echo
  echo "Either export them in your shell, or copy .env.template to .env and fill it in:"
  echo "  cp .env.template .env"
  echo
  exit 1
fi
echo "Credentials found."
echo

# ---------------------------------------------------------------------------
# Virtual environment
# ---------------------------------------------------------------------------
PYTHON="${PYTHON:-python3}"
"$PYTHON" - <<'PYEOF'
import sys
if sys.version_info < (3, 11):
    sys.exit(
        "Error: Prisma AIRS Model Security requires Python 3.11 or newer, "
        f"found {sys.version.split()[0]}. Re-run with PYTHON=/path/to/python3.11+"
    )
PYEOF

if [ ! -d ".venv" ]; then
  echo "Creating virtual environment (.venv)..."
  "$PYTHON" -m venv .venv
fi
# shellcheck disable=SC1091
. .venv/bin/activate
python -m pip install --no-cache-dir --quiet --upgrade pip

# ---------------------------------------------------------------------------
# Pass 1: public dependencies, from public PyPI
# ---------------------------------------------------------------------------
echo "Installing public dependencies from PyPI..."
pip install --no-cache-dir --quiet -r requirements.txt
echo "Done."
echo

# ---------------------------------------------------------------------------
# Pass 2: Palo Alto Networks packages, from the PRIVATE index only
# ---------------------------------------------------------------------------
echo "Authenticating to the Prisma AIRS private PyPI index..."
PYPI_URL="$(./get-pypi-url.sh)"
echo "Done."
echo

echo "Installing ${PRIVATE_PACKAGES[*]} from the private index..."
#
# SECURITY: --index-url, deliberately NOT --extra-index-url.
#
# --extra-index-url does not mean "fall back to". pip queries every configured
# index and installs the HIGHEST version it finds across all of them. A third
# party has already registered placeholder packages named "model-security-client"
# and "airs-schemas" on public PyPI. With --extra-index-url, the moment that
# third party publishes a version number higher than the real one, pip would
# silently install THEIR package instead of the Palo Alto Networks SDK. That is
# a textbook dependency-confusion supply chain attack, on a repo whose whole
# point is ML supply chain security.
#
# --index-url replaces the default index, so these three package names can only
# ever resolve against the tenant's private Artifact Registry. Please do not
# "helpfully" change this back.
#
# --no-deps is required because the private index carries only the Palo Alto
# Networks packages, not their public dependencies. Those are installed in the
# next step, from public PyPI, where they belong.
#
pip install --no-cache-dir --index-url "$PYPI_URL" --no-deps "${PRIVATE_PACKAGES[@]}"
echo "Done."
echo

# ---------------------------------------------------------------------------
# Pass 3: transitive public dependencies of the SDK, from public PyPI
# ---------------------------------------------------------------------------
# Read straight off the installed metadata rather than a hand-maintained list,
# so this keeps working when the SDK changes its dependencies.
echo "Installing SDK transitive dependencies from PyPI..."
python - "${PRIVATE_PACKAGES[@]}" > .sdk-deps.txt <<'PYEOF'
import sys
from importlib.metadata import distribution
from packaging.requirements import Requirement

private = {name.replace("_", "-").lower() for name in sys.argv[1:]}
wanted = set()
for name in sys.argv[1:]:
    for raw in distribution(name).requires or []:
        req = Requirement(raw)
        if req.marker and not req.marker.evaluate():
            continue  # skip optional extras and off-platform requirements
        if req.name.replace("_", "-").lower() in private:
            continue  # already installed from the private index
        wanted.add(str(req))
print("\n".join(sorted(wanted)))
PYEOF
pip install --no-cache-dir --quiet -r .sdk-deps.txt
rm -f .sdk-deps.txt
echo "Done."
echo

# ---------------------------------------------------------------------------
# Verify
# ---------------------------------------------------------------------------
echo "Verifying installation..."
python -c "
from importlib.metadata import version
from model_security_client.api import ModelSecurityAPIClient
from airs_schemas.constants import EvalOutcome
print('  model-security-client', version('model-security-client'))
print('  SDK imports OK')
"
pip check

echo
echo "Setup complete."
echo
echo "Next:"
echo "  source .venv/bin/activate"
echo "  jupyter notebook demo.ipynb"
echo
