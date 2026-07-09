-- Check: Active Wait Events
-- Description: Distribution of current wait events across active sessions
-- Threshold: Informational
-- Compatible: PG 14+

SELECT
    wait_event_type,
    wait_event,
    count(*) AS sessions,
    round(count(*) * 100.0 / nullif(sum(count(*)) OVER(), 0), 1) AS pct
FROM pg_stat_activity
WHERE state = 'active'
  AND wait_event IS NOT NULL
  AND backend_type = 'client backend'
GROUP BY wait_event_type, wait_event
ORDER BY sessions DESC
LIMIT 20;
