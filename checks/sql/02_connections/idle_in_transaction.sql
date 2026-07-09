-- Check: Idle In Transaction Sessions
-- Description: Sessions idle in transaction for over 60 seconds
-- Threshold: >60s WARNING, >5min CRITICAL
-- Compatible: PG 14+

SELECT
    pid,
    usename,
    datname,
    now() - state_change AS idle_duration,
    left(query, 100) AS last_query,
    CASE
        WHEN now() - state_change > interval '5 minutes' THEN 'CRITICAL'
        WHEN now() - state_change > interval '60 seconds' THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_stat_activity
WHERE state = 'idle in transaction'
  AND now() - state_change > interval '60 seconds'
ORDER BY idle_duration DESC;
