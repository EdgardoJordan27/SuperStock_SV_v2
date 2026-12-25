#!/usr/bin/env bash
# Corre dentro de cassandra-seed: restaura desde el snapshot que sigue en el nodo.
# Uso: restore-simple.sh <tag>

set -euo pipefail

TAG="${1:?Uso: restore-simple.sh <tag>}"
KEYSPACE="superstock"
TABLES=("usuarios" "productos" "proveedores" "ventas")
DATA_DIR="${DATA_DIR:-/var/lib/cassandra/data}"

declare -A SNAPSHOT

# Se revisan todas las tablas antes de vaciar cualquiera
for table in "${TABLES[@]}"; do
  dir="$(ls -dt "${DATA_DIR}/${KEYSPACE}/${table}"-*/snapshots/"${TAG}" 2>/dev/null | head -n 1 || true)"
  if [ -z "$dir" ]; then
    echo "ERROR: no hay snapshot '${TAG}' para la tabla ${table}. No se cambio nada." >&2
    exit 1
  fi
  SNAPSHOT[$table]="$dir"
done

WORK="$(mktemp -d /tmp/restore.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT

for table in "${TABLES[@]}"; do
  mkdir -p "${WORK}/${table}"
  find "${SNAPSHOT[$table]}" -maxdepth 1 -type f ! -name manifest.json ! -name schema.cql -exec cp {} "${WORK}/${table}" \;
done
chown -R cassandra:cassandra "$WORK"
chmod 755 "$WORK"

for table in "${TABLES[@]}"; do
  echo "Restaurando ${KEYSPACE}.${table}..."
  cqlsh -e "TRUNCATE ${KEYSPACE}.${table};"
  if ls "${WORK}/${table}"/*-Data.db >/dev/null 2>&1; then
    nodetool import "$KEYSPACE" "$table" "${WORK}/${table}"
  fi
done
