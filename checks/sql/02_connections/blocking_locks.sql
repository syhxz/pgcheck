-- Check: Blocking Locks
-- Description: Show lock waits with blocking and blocked sessions
-- Threshold: Any blocking = WARNING, >5min blocking = CRITICAL
-- Compatible: PG 14+

SELECT
    blocked.pid AS blocked_pid,
    blocked.usename AS blocked_user,
    now() - blocked.query_start AS wait_duration,
    blocking.pid AS blocking_pid,
    blocking.usename AS blocking_user,
    left(blocked.query, 80) AS blocked_query,
    left(blocking.query, 80) AS blocking_query,
    CASE
        WHEN now() - blocked.query_start > interval '5 minutes' THEN 'CRITICAL'
        ELSE 'WARNING'
    END AS status
FROM pg_stat_activity blocked
JOIN pg_locks bl ON bl.pid = blocked.pid AND NOT bl.granted
JOIN pg_locks kl ON kl.locktype = bl.locktype
    AND kl.database IS NOT DISTINCT FROM bl.database
    AND kl.relation IS NOT DISTINCT FROM bl.relation
    AND kl.page IS NOT DISTINCT FROM bl.page
    AND kl.tuple IS NOT DISTINCT FROM bl.tuple
    AND kl.transactionid IS NOT DISTINCT FROM bl.transactionid
    AND kl.classid IS NOT DISTINCT FROM bl.classid
    AND kl.objid IS NOT DISTINCT FROM bl.objid
    AND kl.objsubid IS NOT DISTINCT FROM bl.objsubid
    AND kl.pid != bl.pid
    AND kl.granted
JOIN pg_stat_activity blocking ON blocking.pid = kl.pid
ORDER BY wait_duration DESC;
