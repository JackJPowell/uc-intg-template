# Development Dockerfile with nodemon for auto-reload
FROM python:3.14-slim-bookworm
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/

ENV UV_PROJECT_ENVIRONMENT=/opt/venv \
    UV_PYTHON_DOWNLOADS=never \
    PATH="/opt/venv/bin:$PATH"

WORKDIR /app

# Install nodemon for auto-reload on file changes
RUN apt-get update && apt-get install -y npm && npm install -g nodemon

COPY pyproject.toml uv.lock .python-version ./
RUN uv sync --no-install-project

COPY . .

# TODO: Update the path if you rename the intg-template folder
CMD ["python3", "-u", "intg-template/driver.py"]
