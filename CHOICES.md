# Architecture Decisions

## Base Image

I chose `python:3.12-slim` because it provides the required Python version and is smaller than the standard Python image. It also provides good compatibility with the required Python libraries.

## Multi-Stage Build and Caching

The dependencies are installed in the build stage using uv and the existing lockfile. Only the virtual environment is copied to the runtime stage.

The dependency files are copied before the application code so that Docker can reuse cached layers when only the application code changes.

## Persistent Storage

Two named volumes are used:

- `hf-cache` for the downloaded embedding model.
- `qdrant-storage` for the vector database.

A bind mount is used for the test reports to make them directly accessible on the host.

## Secret Management

The API key is provided through Docker Secrets instead of environment variables. The secret file is excluded from Git and the Docker build context.

Configuration parameters are stored separately in a `.env` file.

## Security Scan

The initial Trivy scan found 60 HIGH and no CRITICAL vulnerabilities. After updating the system packages, the number of HIGH findings was reduced to 51.

The CI pipeline blocks publication if CRITICAL vulnerabilities or HIGH vulnerabilities with available fixes are detected. Remaining vulnerabilities should be monitored.

The image runs as a non-root user and the API key is provided via Docker Secrets.

The detailed scan results can be found in `reports/trivy-report.txt`.

## Published Image

The production image is built, tested, scanned and published
automatically using GitHub Actions.

Registry: ghcr.io/godsend84/verdict-api-docker-exam

Each published image is tagged with the corresponding Git commit SHA.

## Published Image

The production image is automatically built, tested, scanned and published to GitHub Container Registry using GitHub Actions.

Pull command:

`docker pull ghcr.io/godsend84/verdict-api-docker-exam:sha-ad8fd7d8a29f76cbaacb73db6ae2e51afb768b20`

[GitHub Container Registry Package](https://github.com/Godsend84/verdict-api-docker-exam/pkgs/container/verdict-api-docker-exam)
