FROM cloudflare/cloudflared:2026.12.0 AS tunnel
FROM python:3.12-slim-bookworm@sha256:44cf1793efa7c7a476bb0f2cff81443f4a072c90c1cb127e2924933daa3e8c64
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get -y --no-install-recommends upgrade && rm -rf /var/lib/apt/lists/*

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    SQUARES_DATA_DIR=/data \
    FLASK_SECRET_KEY_FILE=/data/.flask-secret \
    NO_AUTOUPDATE=true

WORKDIR /app
COPY --from=tunnel /usr/local/bin/cloudflared /usr/local/bin/cloudflared
COPY pyproject.toml README.md LICENSE app.py config.py database.py ./
RUN pip install --no-cache-dir . \
    && install -d -m 0770 -o 10001 -g 10001 /data
COPY templates/ templates/
COPY static/ static/

USER 10001:10001
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
  CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/', timeout=3).close()"]
CMD ["python", "app.py"]
