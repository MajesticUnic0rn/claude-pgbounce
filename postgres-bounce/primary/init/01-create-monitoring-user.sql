-- Create monitoring user for postgres_exporter
CREATE USER pg_monitor_user WITH PASSWORD 'monitor_secret_789';
GRANT pg_monitor TO pg_monitor_user;

-- Enable pg_stat_statements extension
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
