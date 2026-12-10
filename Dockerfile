# ---- Stage 1: build ----
FROM python:3.12-slim AS build

COPY --from=ghcr.io/astral-sh/uv:0.9.2 /uv /bin/uv

WORKDIR /app

COPY pyproject.toml uv.lock ./

RUN uv sync --frozen --no-dev --no-install-project

# ---- Stage 2: final runtime image ----
FROM python:3.12-slim AS final

WORKDIR /app

RUN useradd --create-home --uid 1000 appuser

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build --chown=appuser:appuser /app/.venv /app/.venv
COPY --chown=appuser:appuser app/ ./app/
COPY --chown=appuser:appuser data/ ./data/

ENV PATH="/app/.venv/bin:$PATH"
ENV HF_HOME=/home/appuser/.cache/huggingface

RUN mkdir -p /home/appuser/.cache/huggingface \
    && chown -R appuser:appuser /home/appuser/.cache

USER appuser

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=120s --retries=3 \
    CMD curl -fsS http://localhost:8000/health || exit 1

ENTRYPOINT ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
