#!/usr/bin/env bash
# Загружает готовые дашборды с grafana.com в monitoring/grafana/dashboards (нужен интернет)
#   1860  — Node Exporter Full
#   14282 — cAdvisor / Docker containers
#   9628  — PostgreSQL Database
set -euo pipefail

TARGET=monitoring/grafana/dashboards
mkdir -p "$TARGET"

declare -A BOARDS=( [1860]=node-exporter [14282]=containers [9628]=postgres )

for id in "${!BOARDS[@]}"; do
  curl -fsSL "https://grafana.com/api/dashboards/${id}/revisions/latest/download" \
    | sed -E 's/\$\{DS_[A-Za-z_]+\}/prometheus/g' > "${TARGET}/${BOARDS[$id]}.json"
  echo "saved ${BOARDS[$id]}.json"
done
ls -l "$TARGET"
