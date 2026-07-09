-- Check: Tables Needing ANALYZE
-- Description: Tables with significant changes since last analyze
-- Threshold: mod_since_analyze > 10% of live rows = WARNING
-- Compatible: PG 14+

SELECT
    schemaname,
    relname,
    n_live_tup,
    n_mod_since_analyze,
    last_autoanalyze,
    last_analyze,
    round(n_mod_since_analyze * 100.0 / nullif(n_live_tup, 0), 1) AS mod_pct,
    CASE
        WHEN n_mod_since_analyze > n_live_tup * 0.1 AND n_live_tup > 1000 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_stat_user_tables
WHERE n_mod_since_analyze > 1000
ORDER BY n_mod_since_analyze DESC
LIMIT 20;
