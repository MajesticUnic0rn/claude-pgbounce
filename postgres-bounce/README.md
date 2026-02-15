# PostgreSQL Full Stack

Docker Compose setup with PostgreSQL 16, streaming replication, PgBouncer connection pooling, pgBackRest backups, and Prometheus + Grafana monitoring.

## Architecture

```
              Clients
                │
          [port 6432]
                │
          ┌───────────┐
          │ PgBouncer  │
          └───────────┘
           /           \
     write              read (future)
         /                \
┌──────────┐        ┌──────────┐
│ Primary  │───────▶│ Replica  │
│ (5432)   │ stream │ (5433)   │
└──────────┘  repl  └──────────┘
      │
┌──────────┐
│pgBackRest│──▶ [local backup volume]
└──────────┘

┌──────────┐   ┌───────────┐   ┌─────────┐
│pg_export │──▶│Prometheus │──▶│ Grafana │
│ (9187)   │   │ (9090)    │   │ (3000)  │
└──────────┘   └───────────┘   └─────────┘
```

## Services

| Service | Port | Description |
|---------|------|-------------|
| pg-primary | 5432 | PostgreSQL 16 primary with WAL archiving |
| pg-replica | 5433 | Streaming read replica |
| pgbouncer | 6432 | Connection pooling (transaction mode) |
| postgres-exporter | 9187 | PostgreSQL metrics exporter |
| prometheus | 9090 | Metrics collection |
| grafana | 3000 | Monitoring dashboards |

## Prerequisites

- Docker and Docker Compose

## Quick Start

```bash
# 1. Start all services
docker compose up -d

# 2. Wait for all containers to become healthy
docker compose ps

# 3. Initialize pgBackRest (first time only)
./scripts/init-pgbackrest.sh

# 4. Verify replication is working
./scripts/check-replication.sh
```

## Connecting

```bash
# Via PgBouncer (recommended)
psql -h localhost -p 6432 -U postgres -d appdb

# Direct to primary
psql -h localhost -p 5432 -U postgres -d appdb

# Direct to replica (read-only)
psql -h localhost -p 5433 -U postgres -d appdb
```

## Default Credentials

| Service | User | Password |
|---------|------|----------|
| PostgreSQL | postgres | supersecret123 |
| Grafana | admin | grafana_admin_123 |

All credentials are configured in `.env`. Change them before any non-local usage.

## Monitoring

- **Grafana**: http://localhost:3000 — pre-provisioned with a PostgreSQL overview dashboard
- **Prometheus**: http://localhost:9090 — scrapes postgres_exporter every 10s

## Backups

pgBackRest is installed in the primary container with local volume storage.

```bash
# Initialize (first time only)
./scripts/init-pgbackrest.sh

# Full backup
./scripts/backup.sh full

# Differential backup
./scripts/backup.sh diff

# Incremental backup
./scripts/backup.sh incr

# Check backup info
docker compose exec pg-primary pgbackrest --stanza=main info
```

## Restore

```bash
# Restore latest backup (stops primary, restores, rebuilds replica)
./scripts/restore.sh

# Point-in-time restore
./scripts/restore.sh "2026-01-15 10:30:00"
```

## Failover

```bash
# Promote replica to primary (manual process)
./scripts/failover.sh
```

The script promotes the replica and prints the manual steps needed to update PgBouncer routing.

## Replication Status

```bash
./scripts/check-replication.sh
```

Shows replication lag, slot status, and replica recovery state.

## Stopping

```bash
# Stop services (preserves data volumes)
docker compose down

# Stop and destroy all data
docker compose down -v
```

## File Structure

```
├── .env                          # Credentials and config vars
├── docker-compose.yml            # All service definitions
├── primary/
│   ├── Dockerfile                # PostgreSQL 16 + pgBackRest
│   ├── postgresql.conf           # Primary config (WAL, replication, archiving)
│   ├── pg_hba.conf               # Authentication rules
│   └── init/
│       ├── 00-create-replication-user.sh
│       └── 01-create-monitoring-user.sql
├── replica/
│   └── entrypoint.sh             # Auto-bootstrap from primary via pg_basebackup
├── pgbouncer/
│   ├── pgbouncer.ini             # Connection pooling config
│   └── userlist.txt              # Bootstrap auth user
├── pgbackrest/
│   └── pgbackrest.conf           # Backup config (local, zstd, 2 full retention)
├── prometheus/
│   └── prometheus.yml            # Scrape targets
├── grafana/
│   └── provisioning/
│       ├── datasources/datasource.yml
│       └── dashboards/
│           ├── dashboard.yml
│           └── postgresql-overview.json
└── scripts/
    ├── backup.sh
    ├── restore.sh
    ├── failover.sh
    ├── check-replication.sh
    └── init-pgbackrest.sh
```
