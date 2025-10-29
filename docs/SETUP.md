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

- **Python:** 3.12 or higher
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
git clone https://github.com/paloaltonetworks/prisma-airs-pickle-demo.git
cd prisma-airs-pickle-demo
```

### Step 2: Create Virtual Environment

**macOS/Linux:**
```bash
python3 -m venv venv
source venv/bin/activate
```

**Windows:**
```cmd
python -m venv venv
venv\Scripts\activate
```

### Step 3: Install Dependencies

```bash
pip install --upgrade pip
pip install -r requirements.txt
```

**Expected output:**
```
Successfully installed model-security-client-1.0.0 jupyter-1.0.0 ...
```

## Obtaining Credentials

You need three pieces of information to use Prisma AIRS:

1. **MODEL_SECURITY_CLIENT_ID** - Service account client ID
2. **MODEL_SECURITY_CLIENT_SECRET** - Service account secret
3. **TSG_ID** - Tenant Service Group ID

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
```

Or set for current session:
```cmd
set MODEL_SECURITY_CLIENT_ID=AIRS@1234567890.iam.panserviceaccount.com
set MODEL_SECURITY_CLIENT_SECRET=your-secret-here
set TSG_ID=1234567890
```

### Option 2: .env File (Local Development)

Create `.env` file in project root:
```bash
MODEL_SECURITY_CLIENT_ID=AIRS@1234567890.iam.panserviceaccount.com
MODEL_SECURITY_CLIENT_SECRET=your-secret-here
TSG_ID=1234567890
```

Then load in Python:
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
# Don't echo the secret for security
```

### Test Python Environment

```bash
python3 -c "import model_security_client; print('✅ SDK installed')"
```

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
from uuid import UUID
import os

# Should see: ✅ Credentials verified
```

If you see "❌ ERROR: Missing environment variables", review the Configuration section.

## Troubleshooting

### Issue: "No module named 'model_security_client'"

**Solution:**
```bash
pip install model-security-client
```

If that fails, you may need the PyPI index URL:
```bash
# Contact Palo Alto Networks support for PyPI credentials
```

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
   - [Troubleshooting](TROUBLESHOOTING.md) - Common issues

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
- **Issues:** https://github.com/paloaltonetworks/prisma-airs-pickle-demo/issues
- **Community:** GitHub Discussions

---

**Setup complete!** 🎉 You're ready to run the demo.
