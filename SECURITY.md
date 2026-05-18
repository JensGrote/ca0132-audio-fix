# Security Policy

## Supported Versions

This project provides fixes through the latest commit on the `main` branch.
There are no versioned releases; always use the latest revision.

## Reporting a Vulnerability

This project is a collection of shell scripts and configuration files.
If you discover a security issue:

1. **Do NOT open a public issue.** Use GitHub's private vulnerability reporting:
   - Go to https://github.com/JensGrote/ca0132-audio-fix/security/advisories
   - Click "New draft security advisory"
2. Describe the issue and its impact.
3. You will receive a response within 7 days.

### What to report

Examples of reportable issues:

- The install script executes untrusted code without verification
- A script exposes sensitive system information
- The udev rule has insecure permissions or side effects
- A dependency (e.g., `alsa-tools`) has a known vulnerability

### What not to report

- Sound not working due to hardware incompatibility (open a regular issue)
- Feature requests or questions about your specific card model

We appreciate responsible disclosure and will acknowledge your report promptly.
