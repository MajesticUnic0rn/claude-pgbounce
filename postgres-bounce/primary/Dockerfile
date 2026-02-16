FROM postgres:16

# Install pgBackRest
RUN apt-get update && apt-get install -y --no-install-recommends \
        pgbackrest \
    && rm -rf /var/lib/apt/lists/*

# Create pgBackRest directories
RUN mkdir -p /etc/pgbackrest /var/lib/pgbackrest /var/log/pgbackrest /tmp/pgbackrest \
    && chown -R postgres:postgres /var/lib/pgbackrest /var/log/pgbackrest /tmp/pgbackrest
