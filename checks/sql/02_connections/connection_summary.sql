-- Check: Connection Summary
-- Description: Connection count by state and usage percentage
-- Threshold: >80% of max_connections = WARNING, >90% = CRITICAL
-- Compatible: PG 14+

WITH conn_stats AS (
    SELECT
        state,
        count(*) AS cnt
    FROM pg_stat_activity
    WHERE backend_type = 'client backend'
    GROUP BY state
),
max_conn AS (
    SELECT setting::int AS max_conn FROM pg_settings WHERE name = 'max_connections'
)
SELECT
    coalesce(state, 'total') AS state,
    cnt,
    round(cnt * 100.0 / m.max_conn, 1) AS pct_of_max,
    CASE
        WHEN cnt * 100.0 / m.max_conn > 90 AND state IS NULL THEN 'CRITICAL'
        WHEN cnt * 100.0 / m.max_conn > 80 AND state IS NULL THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM (
    SELECT state, cnt FROM conn_stats
    UNION ALL
    SELECT NULL, sum(cnt) FROM conn_stats
) t
CROSS JOIN max_conn m
ORDER BY cnt DESC;
