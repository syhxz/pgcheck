-- Check: Tables Needing VACUUM
-- Description: Tables with high dead tuple ratio or old autovacuum
-- Threshold: dead_pct > 20% or no vacuum in 7 days = WARNING
-- Compatible: PG 14+

SELECT
    schemaname,
    relname,
    n_live_tup,
    n_dead_tup,
    round(n_dead_tup * 100.0 / nullif(n_live_tup + n_dead_tup, 0), 1) AS dead_pct,
    last_autovacuum,
    last_vacuum,
    CASE
        WHEN n_dead_tup * 100.0 / nullif(n_live_tup + n_dead_tup, 0) > 20 THEN 'WARNING'
        WHEN last_autovacuum IS NULL AND last_vacuum IS NULL AND n_live_tup > 10000 THEN 'WARNING'
        WHEN last_autovacuum < now() - interval '7 days' AND n_dead_tup > 10000 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_stat_user_tables
WHERE n_dead_tup > 1000
ORDER BY n_dead_tup DESC
LIMIT 30;
