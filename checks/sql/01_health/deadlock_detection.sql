-- Check: Deadlock Detection
-- Description: Count deadlocks since last stats reset
-- Threshold: Any deadlocks = WARNING
-- Compatible: PG 14+

SELECT
    datname,
    deadlocks,
    stats_reset,
    CASE
        WHEN deadlocks > 100 THEN 'CRITICAL'
        WHEN deadlocks > 0 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_stat_database
WHERE datname NOT LIKE 'template%'
  AND deadlocks > 0
ORDER BY deadlocks DESC;
