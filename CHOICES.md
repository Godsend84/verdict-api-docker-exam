## Security Scan

The production image was scanned with Trivy. The scan found 60 HIGH and no CRITICAL vulnerabilities. All findings are related to Debian system packages, not Python packages.

Fixes are available for some packages, including OpenSSL, libc and zstd. Regular updates of the base image and repeated security scans are recommended.

The image runs as a non-root user and sensitive data is provided via Docker Secrets.

The detailed scan results can be found in `reports/trivy-report.txt`.
