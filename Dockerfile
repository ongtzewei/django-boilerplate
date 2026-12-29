# Stage 1: Builder
FROM python:3.13-slim AS builder

# Install uv
RUN python -m pip install --no-cache-dir --only-binary=:all: uv==0.11.25

WORKDIR /django/boilerplate-app

# Copy dependency files
COPY pyproject.toml uv.lock ./

# Install dependencies
# --locked: Sync with lockfile
# --no-dev: Exclude dev dependencies
# --no-install-project: Install only dependencies, not the project itself yet
RUN uv sync --locked --no-build --no-dev --no-install-project

# Stage 2: Final
FROM python:3.13-slim

WORKDIR /django/boilerplate-app

ENV PYTHONUNBUFFERED=1
ENV PATH="/django/boilerplate-app/.venv/bin:$PATH"

# Copy virtualenv from builder
COPY --from=builder /django/boilerplate-app/.venv /django/boilerplate-app/.venv

# SQLite needs write access to the database directory.
RUN useradd --system --create-home django && chown django:django /django/boilerplate-app

COPY manage.py docker-entrypoint.sh ./
COPY app/*.py ./app/
COPY app/migrations/*.py ./app/migrations/
COPY django_boilerplate/*.py ./django_boilerplate/

# Ensure entrypoint is executable
RUN chmod +x docker-entrypoint.sh

USER django

EXPOSE 8080

ENTRYPOINT ["./docker-entrypoint.sh"]
