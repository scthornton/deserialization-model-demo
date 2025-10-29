# Contributing to Prisma AIRS Pickle Demo

Thank you for your interest in contributing! This document provides guidelines for contributing to this demonstration repository.

## Code of Conduct

This project adheres to professional and respectful collaboration standards. By participating, you agree to:

- Be respectful and inclusive
- Focus on constructive feedback
- Prioritize security and responsible disclosure
- Follow ethical security research practices

## How to Contribute

### Reporting Issues

**Bug Reports:**
1. Search existing issues first
2. Use the issue template if available
3. Include:
   - Python version
   - Operating system
   - Steps to reproduce
   - Expected vs actual behavior
   - Error messages or logs

**Feature Requests:**
1. Describe the use case
2. Explain expected benefits
3. Consider security implications
4. Suggest implementation approach

### Pull Requests

**Before Submitting:**
1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature-name`
3. Make your changes
4. Test thoroughly
5. Update documentation if needed

**PR Requirements:**
- Clear description of changes
- Reference related issues
- Pass all existing tests
- Add new tests for new features
- Update README if adding features
- Follow existing code style
- No credentials or secrets in code

**Code Style:**
- Follow PEP 8 for Python code
- Use meaningful variable names
- Add comments for complex logic
- Keep functions focused and small
- Write clear commit messages

### Security Contributions

If contributing security-related changes:

1. **DO NOT** include actual exploits or malicious code beyond educational examples
2. Clearly mark any security-sensitive code
3. Update SECURITY.md if changing threat model
4. Test in isolated environment
5. Consider responsible disclosure implications

### Documentation

Improvements to documentation are always welcome:

- Fix typos or clarify instructions
- Add missing setup steps
- Improve code examples
- Enhance troubleshooting guides
- Add diagrams or visualizations

### Testing

When adding features:

1. Test on clean Python environment
2. Verify with different Python versions (3.12+)
3. Test on multiple operating systems if possible
4. Ensure credentials are not exposed
5. Verify all cells run in Jupyter notebook

## Development Setup

```bash
# Fork and clone
git clone https://github.com/YOUR_USERNAME/prisma-airs-pickle-demo.git
cd prisma-airs-pickle-demo

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Set up environment variables for testing
export MODEL_SECURITY_CLIENT_ID="your-test-credentials"
export MODEL_SECURITY_CLIENT_SECRET="your-test-secret"
export TSG_ID="your-test-tsg"

# Run notebook
jupyter notebook demo.ipynb
```

## Review Process

1. **Submit PR** - Include description and context
2. **Automated Checks** - PR must pass (if configured)
3. **Code Review** - Maintainer reviews changes
4. **Feedback** - Address review comments
5. **Approval** - Maintainer approves and merges
6. **Release** - Changes included in next release

## What We're Looking For

**High Priority:**
- Bug fixes
- Documentation improvements
- Test coverage enhancements
- Cross-platform compatibility fixes
- Security best practice improvements

**Medium Priority:**
- New educational examples
- Enhanced visualizations
- Additional use case demos
- Performance improvements

**Low Priority:**
- Cosmetic changes
- Minor refactoring
- Optional features

## What We Won't Accept

- Malicious code or actual exploits (beyond educational examples)
- Credentials or secrets in code
- Breaking changes without migration path
- Undocumented features
- Code without tests (for new features)
- Non-inclusive language

## Questions?

- **General Questions:** Open a GitHub Discussion
- **Bug Reports:** Open an Issue
- **Security Issues:** Email security@paloaltonetworks.com
- **Feature Ideas:** Open an Issue with [FEATURE] tag

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

**Thank you for contributing to ML security education!**
