# Python 3.12 is the newest release supported by the pinned psycopg2-binary 2.9.9 wheels.
FROM python:3.12-slim-bookworm

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

# Install dependencies first so this layer is cached until requirements.txt changes.
# No apt packages are needed: psycopg2-binary ships its own libpq in the wheel.
COPY requirements.txt .
RUN pip install -r requirements.txt

COPY app.py config.py ./

# Run as an unprivileged user.
RUN useradd --system --uid 10001 --no-create-home appuser
USER appuser

EXPOSE 5153

# ONE worker on purpose: APScheduler starts when app.py is imported, so every
# worker process would run its own 30-second analytics job and duplicate the logs.
# Threads give request concurrency. --access-logfile - writes health-check hits
# to stdout so they appear in CloudWatch.
CMD ["gunicorn", "--bind", "0.0.0.0:5153", "--workers", "1", "--threads", "4", "--access-logfile", "-", "--error-logfile", "-", "app:app"]
