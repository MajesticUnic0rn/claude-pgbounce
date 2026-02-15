#!/bin/bash
set -euo pipefail

echo "=== Replication Status ==="

echo ""
echo "--- Primary: pg_stat_replication ---"
docker compose exec pg-primary psql -U postgres -x -c "
    SELECT
        client_addr,
        application_name,
        state,
        sync_state,
        sent_lsn,
        write_lsn,
        flush_lsn,
        replay_lsn,
        (sent_lsn - replay_lsn) AS replication_lag_bytes,
        write_lag,
        flush_lag,
        replay_lag
    FROM pg_stat_replication;
"

echo ""
echo "--- Primary: Replication Slots ---"
docker compose exec pg-primary psql -U postgres -c "
    SELECT slot_name, slot_type, active, restart_lsn, confirmed_flush_lsn
    FROM pg_replication_slots;
"

echo ""
echo "--- Replica: Recovery Status ---"
docker compose exec pg-replica psql -U postgres -c "
    SELECT pg_is_in_recovery() AS is_replica,
           pg_last_wal_receive_lsn() AS last_received,
           pg_last_wal_replay_lsn() AS last_replayed,
           pg_last_xact_replay_timestamp() AS last_replay_time;
"
