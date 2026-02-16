#!/bin/bash
set -euo pipefail

echo "=== Initializing pgBackRest ==="

echo "Step 1: Creating stanza..."
docker compose exec -u postgres pg-primary pgbackrest --stanza=main stanza-create

echo "Step 2: Verifying stanza..."
docker compose exec -u postgres pg-primary pgbackrest --stanza=main check

echo "Step 3: Running initial full backup..."
docker compose exec -u postgres pg-primary pgbackrest --stanza=main --type=full backup

echo "Step 4: Listing backups..."
docker compose exec -u postgres pg-primary pgbackrest --stanza=main info

echo "=== pgBackRest initialization complete ==="
