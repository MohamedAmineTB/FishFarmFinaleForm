#!/bin/bash
# Starts PostgreSQL, prepares the demo farm, then runs the API, the pipeline and nginx.
set -e
export PORT="${PORT:-10000}"
PGDATA=/var/lib/postgresql/data

if [ ! -s "$PGDATA/PG_VERSION" ]; then
  mkdir -p "$PGDATA"
  chown -R postgres:postgres /var/lib/postgresql
  runuser -u postgres -- initdb -D "$PGDATA" -U fishfarm --auth=trust --encoding=UTF8 --locale=C.UTF-8 >/dev/null
fi
mkdir -p /var/run/postgresql && chown postgres:postgres /var/run/postgresql
runuser -u postgres -- pg_ctl -D "$PGDATA" -l /tmp/postgres.log -w \
  -o "-c listen_addresses=127.0.0.1 -c shared_buffers=32MB -c max_connections=40" start
createdb -h 127.0.0.1 -U fishfarm fishfarm 2>/dev/null || true

cd /app/backend
alembic upgrade head
python -m app.seed
python -m app.assistant.ingest

uvicorn app.main:app --host 127.0.0.1 --port 8000 --proxy-headers --forwarded-allow-ips='*' &
python -m app.pipeline.runner &

envsubst '${PORT}' < /etc/nginx/fishfarm.conf.template > /etc/nginx/conf.d/fishfarm.conf
nginx -g 'daemon off;' &

# stop the container if any part stops, so the host restarts it
wait -n
exit 1
