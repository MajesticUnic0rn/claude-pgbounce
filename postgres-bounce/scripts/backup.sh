#!/bin/bash
set -euo pipefail

BACKUP_TYPE="${1:-full}"

echo "=== Running ${BACKUP_TYPE} backup ==="
docker compose exec -u postgres pg-primary pgbackrest \
    --stanza=main \
    --type="${BACKUP_TYPE}" \
    backup

echo "=== Backup complete ==="
docker compose exec -u postgres pg-primary pgbackrest --stanza=main info
