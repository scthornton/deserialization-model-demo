# Setup Guide

Complete installation and configuration guide for the Prisma AIRS Pickle Demo.

## Table of Contents

- [System Requirements](#system-requirements)
- [Installation](#installation)
- [Obtaining Credentials](#obtaining-credentials)
- [Configuration](#configuration)
- [Verification](#verification)
- [Next Steps](#next-steps)

## System Requirements

### Minimum Requirements

- **Python:** 3.11 or higher (Prisma AIRS Model Security does not support 3.10 or older)
- **Operating System:** macOS, Linux, or Windows
- **Memory:** 2GB RAM (4GB recommended)
- **Disk Space:** 500MB free space
- **Internet:** Broadband connection for model scanning

### Software Dependencies

- pip (Python package installer)
- virtualenv or venv
- Jupyter Notebook
- Git (for cloning repository)

## Installation

### Step 1: Clone Repository

```bash
git clone https://github.com/scthornton/deserialization-model-demo.git
cd deserialization-model-demo
```

### Step 2: Provide Credentials

```bash
cp .env.template .env
# edit .env and fill in MODEL_SECURITY_CLIENT_ID, MODEL_SECURITY_CLIENT_SECRET,
# TSG_ID, and MODEL_SECURITY_SECURITY_GROUP_UUID
```

See [Obtaining Credentials](#obtaining-credentials) below.

### Step 3: Run the Setup Script

```bash
./setup-sdk.sh
```

`setup-sdk.sh` creates `.venv`, installs the public dependencies, authenticates to your
tenant's private PyPI index, and installs `model-security-client` from it.

**Expected tail of output:**
```
Verifying installation...
  model-security-client 1.1.x
  SDK imports OK
No broken requirements found.

Setup complete.
```

Then activate it:

```bash
source .venv/bin/activate
```

### Why not just `pip install -r requirements.txt`?

Because `model-security-client` is **not published on public PyPI**. It is served from a
per-tenant private index whose URL the Prisma AIRS Management API issues after an OAuth
exchange against your service account. `requirements.txt` therefore lists only the public
dependencies.

There is also an active dependency-confusion hazard: a third party has registered
placeholder packages named `model-security-client` and `airs-schemas` on public PyPI. The
install must use `--index-url` (private index only) for those names, **never**
`--extra-index-url`, because `--extra-index-url` makes pip pick the highest version
across all indexes and would hand the install to whoever controls the public name the
moment they bump their version number. See the README section "Installing the SDK
(private index)".

**Windows note:** `setup-sdk.sh` is a bash script. Run it under WSL or Git Bash, or
follow the manual steps in the README under "Doing it by hand" using
`.venv\Scripts\activate`.

## Obtaining Credentials

You need four pieces of information to use Prisma AIRS:

1. **MODEL_SECURITY_CLIENT_ID** - Service account client ID
2. **MODEL_SECURITY_CLIENT_SECRET** - Service account secret
3. **TSG_ID** - Tenant Service Group ID
4. **MODEL_SECURITY_SECURITY_GROUP_UUID** - UUID of a HuggingFace security group in your
   own tenant. Tenant specific, there is no shared default.

### Getting Credentials from Strata Cloud Manager

1. **Log in to Strata Cloud Manager:**
   - URL: https://strata.paloaltonetworks.com
   - Use your Palo Alto Networks credentials

2. **Navigate to Service Accounts:**
   - Click **Settings** (gear icon)
   - Select **Identity & Access**
   - Click **Service Accounts** tab

3. **Create New Service Account:**
   - Click **Add Service Account**
   - **Name:** `Prisma AIRS Demo`
   - **Description:** `Service account for ML model security demo`

4. **Assign Permissions:**
   - Select **Custom Role** or **Superuser**
   - Enable **AI Model Security** permissions
   - At minimum, grant:
     - `ai_ms_pypi_auth` - SDK authentication
     - `ai_ms.scans` - Model scanning
     - `ai_ms.security_groups` - Access security groups

5. **Generate Credentials:**
   - Click **Save**
   - **Copy the Client ID** - Looks like: `AIRS@1234567890.iam.panserviceaccount.com`
   - **Copy the Client Secret** - Looks like: `a1b2c3d4-e5f6-7890-abcd-ef1234567890`
   - ⚠️ **Important:** Secret shown only once - save it securely!

6. **Get TSG ID:**
   - Navigate to **Common Services** → **Tenant Management**
   - Find your tenant in the list
   - Copy the **TSG ID** (numeric, like: `1234567890`)

## Configuration

### Option 1: Environment Variables (Recommended)

**macOS/Linux:**

Add to `~/.bashrc` or `~/.zshrc`:
```bash
export MODEL_SECURITY_CLIENT_ID="AIRS@1234567890.iam.panserviceaccount.com"
export MODEL_SECURITY_CLIENT_SECRET="your-secret-here"
export TSG_ID="1234567890"
export MODEL_SECURITY_SECURITY_GROUP_UUID="your-security-group-uuid"
```

Then reload:
```bash
source ~/.bashrc  # or ~/.zshrc
```

**Windows:**

Set permanently via System Properties:
```cmd
setx MODEL_SECURITY_CLIENT_ID "AIRS@1234567890.iam.panserviceaccount.com"
setx MODEL_SECURITY_CLIENT_SECRET "your-secret-here"
setx TSG_ID "1234567890"
setx MODEL_SECURITY_SECURITY_GROUP_UUID "your-security-group-uuid"
```

Or set for current session:
```cmd
set MODEL_SECURITY_CLIENT_ID=AIRS@1234567890.iam.panserviceaccount.com
set MODEL_SECURITY_CLIENT_SECRET=your-secret-here
set TSG_ID=1234567890
set MODEL_SECURITY_SECURITY_GROUP_UUID=your-security-group-uuid
```

### Option 2: .env File (Recommended for this demo)

`setup-sdk.sh` reads `.env` automatically. Copy the template and fill it in:
```bash
cp .env.template .env
```

```bash
MODEL_SECURITY_CLIENT_ID=AIRS@1234567890.iam.panserviceaccount.com
MODEL_SECURITY_CLIENT_SECRET=your-secret-here
TSG_ID=1234567890
MODEL_SECURITY_SECURITY_GROUP_UUID=your-security-group-uuid
```

Jupyter does not read `.env` on its own. Either export the variables in the shell you
launch Jupyter from, or load them in the notebook:
```python
from dotenv import load_dotenv
load_dotenv()
```

⚠️ **Security:** Never commit `.env` to Git! It's in `.gitignore` by default.

## Verification

### Test Environment Variables

```bash
echo $MODEL_SECURITY_CLIENT_ID
echo $TSG_ID
echo $MODEL_SECURITY_SECURITY_GROUP_UUID
# Don't echo the secret for security
```

### Test Python Environment

```bash
source .venv/bin/activate
python -c "import model_security_client; print('✅ SDK installed')"
python -c "from importlib.metadata import version; print(version('model-security-client'))"
```

The version must be 1.x. If it prints `0.0.1`, you installed the public placeholder
package, not the Palo Alto Networks SDK. See Troubleshooting below.

### Test Jupyter

```bash
jupyter notebook --version
```

### Launch Demo

```bash
jupyter notebook demo.ipynb
```

Your browser should open automatically to the notebook.

### Run First Cell

In the notebook, run the first cell (Shift+Enter):

```python
from model_security_client.api import ModelSecurityAPIClient
from airs_schemas.constants import EvalOutcome
from uuid import UUID
import os

# Should see: ✅ Credentials verified
```

If you see "❌ ERROR: Missing environment variables", review the Configuration section.

## Troubleshooting

### Issue: "No module named 'model_security_client'"

`pip install model-security-client` on its own does **not** work. The package is not on
public PyPI, and the name is squatted there by an unrelated placeholder package.

**Solution:** run the setup script, which resolves your tenant's private index and
installs from it:
```bash
./setup-sdk.sh
source .venv/bin/activate
```

If `setup-sdk.sh` fails at the authentication step, the service account is usually
missing the `ai_ms_pypi_auth` permission. You can test the index resolution on its own:
```bash
./get-pypi-url.sh > /dev/null && echo "private index reachable"
```
(Do not print the URL itself, it embeds a credential.)

### Issue: pip installed version 0.0.1 of `model-security-client`

You resolved against public PyPI, which only has an unrelated placeholder at 0.0.1.
Uninstall it and re-run `./setup-sdk.sh`:
```bash
pip uninstall -y model-security-client airs-schemas
pip cache purge
./setup-sdk.sh
```

Always use `--no-cache-dir` when installing from the private index. A cached wheel from a
public-PyPI query can make a later `--upgrade` silently no-op on the wrong package.

### Issue: `ResolutionImpossible` when installing from the private index

Expected if you pass `--index-url <private>` without `--no-deps`. The private index
carries only the Palo Alto Networks packages, not their public dependencies such as
`click` or `bigtree`. `setup-sdk.sh` installs the public dependencies separately, from
public PyPI. Do not "fix" this by adding `--extra-index-url`; see the README for why.

### Issue: "MODEL_SECURITY_SECURITY_GROUP_UUID is not set"

The notebook needs a security group from **your own** tenant. Create one in Strata Cloud
Manager under Insights -> Prisma AIRS -> Model Security -> Security Groups with
HuggingFace as the source type, then put its UUID in `.env`. There is no shared default.

### Issue: "Missing environment variables"

**Solution:**
1. Verify variables are set: `echo $MODEL_SECURITY_CLIENT_ID`
2. Restart terminal after setting
3. Ensure no typos in variable names
4. Check spelling: `MODEL_SECURITY_CLIENT_ID` not `MODEL_SECURITY_CLIENT_id`

### Issue: "Authentication failed"

**Solution:**
1. Verify CLIENT_ID format: `AIRS@NUMBERS.iam.panserviceaccount.com`
2. Check SECRET is the full UUID
3. Confirm TSG_ID is numeric only
4. Ensure service account has AI Model Security permissions
5. Try regenerating credentials in Strata Cloud Manager

### Issue: Jupyter won't start

**Solution:**
```bash
# Reinstall Jupyter
pip uninstall jupyter notebook
pip install jupyter notebook

# Try alternate port
jupyter notebook --port=8889
```

### Issue: "SSL Certificate Error"

**Solution:**
```bash
# Update certificates
pip install --upgrade certifi

# macOS specific
/Applications/Python\ 3.12/Install\ Certificates.command
```

## Next Steps

Once setup is complete:

1. **Run the Demo:**
   - Open `demo.ipynb` in Jupyter
   - Run cells sequentially with Shift+Enter
   - Watch live model scans

2. **Review Documentation:**
   - [Technical Analysis](TECHNICAL_ANALYSIS.md) - Deep dive
   - [Troubleshooting](#troubleshooting) - Common issues, above

3. **Customize:**
   - Scan your own models
   - Adapt for CI/CD integration
   - Create custom security policies

## Security Best Practices

✅ **Do:**
- Store credentials in environment variables
- Use service accounts, not personal credentials
- Rotate credentials regularly
- Grant minimum required permissions

❌ **Don't:**
- Hardcode credentials in code
- Commit secrets to Git
- Share credentials via email or chat
- Use production credentials for demos

## Support

- **Documentation:** https://docs.paloaltonetworks.com/prisma/prisma-airs
- **Issues:** https://github.com/scthornton/deserialization-model-demo/issues
- **Community:** GitHub Discussions

---

**Setup complete!** 🎉 You're ready to run the demo.
