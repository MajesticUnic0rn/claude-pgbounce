#!/bin/bash
set -e

echo "=== Creating replication user and slot ==="
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    CREATE USER ${REPL_USER} WITH REPLICATION LOGIN PASSWORD '${REPL_PASSWORD}';
    SELECT pg_create_physical_replication_slot('replication_slot_replica1');
    GRANT pg_read_all_stats TO ${REPL_USER};
EOSQL
echo "=== Replication user and slot created ==="
