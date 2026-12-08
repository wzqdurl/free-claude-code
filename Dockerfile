# Free Claude Code — hosted (Railway / Docker)
# Upstream: https://github.com/Alishahryar1/free-claude-code
# This Dockerfile adds ONLY the hosted deployment layer. No provider keys
# or tokens are baked into the image; everything secret comes from env vars.
FROM python:3.14.10-slim-bookworm

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    UV_NO_PROGRESS=1 \
    SETUPTOOLS_SCM_PRETEND_VERSION=0.0.0+hosted \
    HOST=0.0.0.0 \
    PORT=8082 \
    FCC_OPEN_BROWSER=false \
    MESSAGING_PLATFORM=none

# uv binary (no installer script, no shell pipe)
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

WORKDIR /app

# Dependencies first for layer caching
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project

# Application source (README is referenced by pyproject)
COPY README.md LICENSE ./
COPY src ./src

RUN uv sync --locked --no-dev

# curl for the healthcheck; nothing else
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

EXPOSE 8082

HEALTHCHECK --interval=30s --timeout=5s --start-period=90s --retries=3 \
    CMD curl -fsS "http://127.0.0.1:${PORT:-8082}/health" || exit 1

# fcc-server is the FastAPI proxy. Admin UI stays loopback-only upstream,
# so hosted config is done ONLY through env vars (see DEPLOY.md).
CMD ["/app/.venv/bin/fcc-server"]
