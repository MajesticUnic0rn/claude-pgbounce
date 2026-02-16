-- Create monitoring user for postgres_exporter
CREATE USER monitor_user WITH PASSWORD 'monitor_secret_789';
GRANT pg_monitor TO monitor_user;

-- Enable pg_stat_statements extension
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
