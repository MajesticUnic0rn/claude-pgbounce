#!/bin/bash
set -e

PGDATA="${PGDATA:-/var/lib/postgresql/data}"
PRIMARY_HOST="${PRIMARY_HOST:-pg-primary}"
PRIMARY_PORT="${PRIMARY_PORT:-5432}"

echo "=== PostgreSQL Replica Entrypoint ==="
echo "Primary: ${PRIMARY_HOST}:${PRIMARY_PORT}"
echo "PGDATA:  ${PGDATA}"

# Step 1: Wait for primary to be ready
echo "Waiting for primary to be ready..."
export PGPASSWORD="${REPL_PASSWORD}"
until pg_isready -h "${PRIMARY_HOST}" -p "${PRIMARY_PORT}" -U "${REPL_USER}"; do
    echo "  Primary not ready yet. Retrying in 2s..."
    sleep 2
done
echo "Primary is ready."

# Step 2: If PGDATA is empty, take base backup
if [ ! -f "${PGDATA}/PG_VERSION" ]; then
    echo "No existing data found. Running pg_basebackup..."
    rm -rf "${PGDATA}"/*

    # Run pg_basebackup as postgres user
    export PGPASSWORD="${REPL_PASSWORD}"
    gosu postgres pg_basebackup \
        -h "${PRIMARY_HOST}" \
        -p "${PRIMARY_PORT}" \
        -U "${REPL_USER}" \
        -D "${PGDATA}" \
        -Fp \
        -Xs \
        -P \
        -R \
        -S replication_slot_replica1

    echo "Base backup complete."
else
    echo "Existing data found. Skipping pg_basebackup."
    gosu postgres touch "${PGDATA}/standby.signal"
fi

# Step 3: Fix permissions
chown -R postgres:postgres "${PGDATA}"
chmod 0700 "${PGDATA}"

# Step 4: Ensure primary_conninfo exists
if ! grep -q "primary_conninfo" "${PGDATA}/postgresql.auto.conf" 2>/dev/null; then
    gosu postgres tee -a "${PGDATA}/postgresql.auto.conf" > /dev/null <<EOF
primary_conninfo = 'host=${PRIMARY_HOST} port=${PRIMARY_PORT} user=${REPL_USER} password=${REPL_PASSWORD} application_name=replica1'
primary_slot_name = 'replication_slot_replica1'
EOF
fi

# Step 5: Start PostgreSQL in replica mode as postgres user
echo "Starting PostgreSQL replica..."
exec gosu postgres postgres \
    -c hot_standby=on \
    -c hot_standby_feedback=on \
    -c max_connections=200 \
    -c shared_buffers=128MB
