FROM cloudflare/cloudflared:2026.12.0 AS tunnel
FROM python:3.12-alpine@sha256:cacea6413405af7efdaae645a67f890109dc8a3b5f138162491a2e56e87306a8
RUN apk upgrade --no-cache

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
