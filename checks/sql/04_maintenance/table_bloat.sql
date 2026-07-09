-- Check: Table Bloat Estimation
-- Description: Estimate table bloat based on statistics (no pgstattuple needed)
-- Threshold: >30% bloat WARNING, >50% CRITICAL
-- Compatible: PG 14+

SELECT
    schemaname,
    relname,
    n_live_tup,
    n_dead_tup,
    round(n_dead_tup * 100.0 / nullif(n_live_tup + n_dead_tup, 0), 1) AS dead_pct,
    pg_size_pretty(pg_total_relation_size(schemaname || '.' || relname)) AS total_size,
    last_autovacuum,
    CASE
        WHEN n_dead_tup * 100.0 / nullif(n_live_tup + n_dead_tup, 0) > 50 THEN 'CRITICAL'
        WHEN n_dead_tup * 100.0 / nullif(n_live_tup + n_dead_tup, 0) > 30 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_stat_user_tables
WHERE n_dead_tup > 10000
ORDER BY n_dead_tup DESC
LIMIT 20;
