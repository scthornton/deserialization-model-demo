# Security Policy

## Educational Purpose

This repository contains educational materials demonstrating security vulnerabilities in machine learning models. The code and models are provided for:

- Security research and education
- Demonstration of Prisma AIRS Model Security capabilities
- ML security awareness training
- Development of defensive security controls

## Responsible Disclosure

⚠️ **Important Security Notice:**

1. **This demo contains exploit code** - The malicious model includes a genuine CWE-502 pickle deserialization exploit
2. **For educational use only** - Do not use these techniques against systems you don't own or have permission to test
3. **Safe demo environment** - The exploit URLs are non-functional examples (attacker-c2.com)
4. **No actual harm** - The models cannot cause damage when scanned with Prisma AIRS

## Reporting Security Issues

If you discover a security vulnerability in this demo repository:

1. **DO NOT** open a public GitHub issue
2. Email security concerns to: security@paloaltonetworks.com
3. Include:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested remediation (if any)

We will respond within 48 hours and work with you to address the issue responsibly.

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.0.x   | :white_check_mark: |

## Security Best Practices

When using this demo:

### Do:
- ✅ Use in isolated demo environments
- ✅ Set environment variables for credentials (never hardcode)
- ✅ Review code before execution
- ✅ Follow principle of least privilege for service accounts
- ✅ Educate users on ML security risks

### Don't:
- ❌ Deploy malicious models to production systems
- ❌ Test against systems without authorization
- ❌ Commit credentials to Git
- ❌ Use in production environments without proper isolation
- ❌ Modify exploit code for malicious purposes

## Malicious Model Disclosure

The following models in this demo contain intentional security vulnerabilities:

### scthornton/chronos-t5-small-poisoned-demo

**Vulnerability:** CWE-502 Deserialization of Untrusted Data
**Component:** `malicious_checkpoint.pkl`
**Payload:** Simulated AWS credential exfiltration
**Status:** Hosted publicly on HuggingFace for demonstration purposes
**Mitigation:** Blocked by Prisma AIRS Model Security

**Important:** This model is flagged publicly and is used solely for security demonstrations. It poses no risk when scanned properly with Prisma AIRS.

## Safe Handling

If you download the malicious demo model:

1. **Never execute `pickle.load()` on the malicious checkpoint**
2. Use Prisma AIRS to scan before any interaction
3. Keep in isolated/sandboxed environment
4. Delete after demo completion
5. Do not redistribute without security warnings

## Credential Management

This demo requires Prisma AIRS credentials:

1. **Never commit credentials to Git** - Use environment variables
2. **Use service accounts** - Not personal user accounts
3. **Limit permissions** - Grant only necessary scopes
4. **Rotate regularly** - Follow your organization's rotation policy
5. **Revoke after demo** - If using temporary credentials

## Compliance

This demonstration complies with:

- OWASP Security Testing Guidelines
- Responsible Vulnerability Disclosure standards
- Educational security research best practices

## Contact

For security-related questions:
- Email: security@paloaltonetworks.com
- Documentation: https://docs.paloaltonetworks.com/prisma/prisma-airs

---

**Last Updated:** 2025-10-28
**Policy Version:** 1.0
