-- Check: Long-Running Transactions
-- Description: Transactions running longer than 5 minutes
-- Threshold: >5min WARNING, >30min CRITICAL
-- Compatible: PG 14+

SELECT
    pid,
    usename,
    datname,
    now() - xact_start AS duration,
    state,
    left(query, 100) AS query_preview,
    CASE
        WHEN now() - xact_start > interval '30 minutes' THEN 'CRITICAL'
        WHEN now() - xact_start > interval '5 minutes' THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_stat_activity
WHERE xact_start IS NOT NULL
  AND state != 'idle'
  AND now() - xact_start > interval '5 minutes'
  AND backend_type = 'client backend'
ORDER BY duration DESC;
