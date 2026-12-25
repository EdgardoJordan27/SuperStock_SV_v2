#!/usr/bin/env bash
# Corre dentro de cada nodo: importa las tablas desde el backup exportado.
# Uso: restore-node-inner.sh <keyspace> <tag> <tabla>...

set -euo pipefail

KEYSPACE="$1"
TAG="$2"
shift 2

ARCHIVE="/tmp/restore-${TAG}.tar.gz"
WORK="$(mktemp -d /tmp/restore.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT

tar xzf "$ARCHIVE" -C "$WORK"

for table in "$@"; do
  src="$(find "$WORK" -type d -path "*/${KEYSPACE}/${table}-*/snapshots/${TAG}" | head -n 1)"
  if [ -z "$src" ] || ! ls "$src"/*-Data.db >/dev/null 2>&1; then
    echo "  ${table}: sin datos en el backup"
    continue
  fi
  dest="${WORK}/import/${table}"
  mkdir -p "$dest"
  find "$src" -maxdepth 1 -type f ! -name manifest.json ! -name schema.cql -exec cp {} "$dest" \;
  chown -R cassandra:cassandra "$WORK"
  chmod 755 "$WORK"
  nodetool import "$KEYSPACE" "$table" "$dest"
  echo "  ${table}: importada"
done

rm -f "$ARCHIVE"
