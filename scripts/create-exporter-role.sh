#!/usr/bin/env bash
# Создаёт роль metrics_ro с правом чтения статистики в inv-db (нужна для pg-exporter)
set -euo pipefail

set -a; source .env; set +a
: "${PG_EXPORTER_PASSWORD:?задайте PG_EXPORTER_PASSWORD в .env}"

docker exec -i inv-db psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" <<SQL
DO \$\$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'metrics_ro') THEN
    CREATE ROLE metrics_ro LOGIN PASSWORD '${PG_EXPORTER_PASSWORD}';
  END IF;
END
\$\$;
GRANT CONNECT ON DATABASE ${DB_NAME} TO metrics_ro;
GRANT pg_monitor TO metrics_ro;
SQL
echo "роль metrics_ro готова"
