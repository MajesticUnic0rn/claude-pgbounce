#!/bin/bash
set -euo pipefail

TARGET_OPTION=""
if [ -n "${1:-}" ]; then
    TARGET_OPTION="--type=time --target=$1 --target-action=promote"
fi

echo "=== Restore Process ==="
echo "WARNING: This will stop the primary and restore from backup."
read -p "Continue? (yes/no): " CONFIRM
if [ "$CONFIRM" != "yes" ]; then
    echo "Aborted."
    exit 1
fi

echo "Step 1: Stopping primary..."
docker compose stop pg-primary

echo "Step 2: Running restore..."
docker compose run --rm \
    -v pg-primary-data:/var/lib/postgresql/data \
    -v pgbackrest-repo:/var/lib/pgbackrest \
    -v "$(pwd)/pgbackrest/pgbackrest.conf:/etc/pgbackrest/pgbackrest.conf:ro" \
    --entrypoint pgbackrest \
    pg-primary \
    --stanza=main --delta ${TARGET_OPTION} restore

echo "Step 3: Starting primary..."
docker compose start pg-primary

echo "Step 4: Rebuilding replica..."
docker compose stop pg-replica
docker volume rm postgres-bounce_pg-replica-data 2>/dev/null || true
docker compose up -d pg-replica

echo "=== Restore complete ==="
