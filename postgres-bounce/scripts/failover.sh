#!/bin/bash
set -euo pipefail

echo "=== Manual Failover: Promoting Replica to Primary ==="
echo "WARNING: This promotes pg-replica to a standalone primary."
echo "You must manually reconfigure PgBouncer afterward."
read -p "Continue? (yes/no): " CONFIRM
if [ "$CONFIRM" != "yes" ]; then
    echo "Aborted."
    exit 1
fi

echo "Step 1: Promoting replica..."
docker compose exec pg-replica pg_ctl promote -D /var/lib/postgresql/data

echo "Step 2: Verifying promotion..."
sleep 3
docker compose exec pg-replica psql -U postgres -c "SELECT pg_is_in_recovery();"

echo ""
echo "=== Next steps (manual): ==="
echo "1. Update pgbouncer/pgbouncer.ini: change host=pg-primary to host=pg-replica"
echo "2. Reload PgBouncer: docker compose kill -s HUP pgbouncer"
echo "3. Stop old primary: docker compose stop pg-primary"
