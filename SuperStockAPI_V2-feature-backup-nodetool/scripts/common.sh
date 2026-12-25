#!/usr/bin/env bash
# Variables y funciones compartidas por los scripts de restauracion.

KEYSPACE="superstock"
NODES=("cassandra-seed" "cassandra-node2")
TABLES=("usuarios" "productos" "proveedores" "ventas")
MANUAL_DIR="${SCRIPT_DIR}/../backups/manual"

require_cluster_healthy() {
  local arriba
  arriba="$(docker exec cassandra-seed nodetool status | grep -c '^UN' || true)"
  if [ "$arriba" -lt "${#NODES[@]}" ]; then
    echo "ERROR: el cluster no esta listo (${arriba} de ${#NODES[@]} nodos en estado UN)" >&2
    exit 1
  fi
}

truncate_tables() {
  local table
  for table in "${TABLES[@]}"; do
    echo "Vaciando ${KEYSPACE}.${table}..."
    docker exec cassandra-seed cqlsh -e "TRUNCATE ${KEYSPACE}.${table};"
  done
}
