# One-container FishFarm for free hosting (Render, Koyeb, any Docker host).
# Runs PostgreSQL + pgvector, the API, the sensor pipeline and nginx together.
# The demo farm is loaded fresh on every start, so a sleeping free instance wakes up clean.
# Build context = repository root:  docker build -f deploy/Dockerfile -t fishfarm .
FROM node:22-alpine AS web
WORKDIR /app
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci --ignore-scripts
COPY frontend/ ./
RUN npm run build

FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1 \
    PATH=/opt/venv/bin:/usr/lib/postgresql/16/bin:$PATH \
    DATABASE_URL=postgresql+psycopg://fishfarm@127.0.0.1:5432/fishfarm \
    MODEL_DIR=/app/ml/artifacts \
    CORS_ORIGINS=http://localhost \
    PORT=10000 \
    MALLOC_ARENA_MAX=2
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3.12 python3.12-venv postgresql-16 postgresql-16-pgvector \
      nginx gettext-base ca-certificates \
 && rm -rf /var/lib/apt/lists/* /etc/nginx/sites-enabled/default \
 && python3.12 -m venv /opt/venv
WORKDIR /app/backend
COPY backend/requirements.txt ./
RUN pip install -r requirements.txt
COPY backend/ ./
COPY kb/ /app/kb/
COPY ml/ /app/ml/
COPY evals/ /app/evals/
COPY --from=web /app/dist /usr/share/nginx/html
COPY deploy/nginx.conf.template /etc/nginx/fishfarm.conf.template
COPY deploy/start.sh /start.sh
RUN chmod +x /start.sh
EXPOSE 10000
CMD ["/start.sh"]
