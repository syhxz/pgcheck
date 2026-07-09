-- Check: Lock Wait Tree (Recursive)
-- Description: Show recursive blocking tree with root blockers
-- Threshold: Informational
-- Compatible: PG 14+

WITH RECURSIVE lock_tree AS (
    SELECT
        blocked.pid AS blocked_pid,
        blocking.pid AS blocking_pid,
        blocked.usename AS blocked_user,
        blocking.usename AS blocking_user,
        1 AS depth,
        ARRAY[blocking.pid] AS path
    FROM pg_stat_activity blocked
    JOIN pg_locks bl ON bl.pid = blocked.pid AND NOT bl.granted
    JOIN pg_locks kl ON kl.locktype = bl.locktype
        AND kl.database IS NOT DISTINCT FROM bl.database
        AND kl.relation IS NOT DISTINCT FROM bl.relation
        AND kl.pid != bl.pid AND kl.granted
    JOIN pg_stat_activity blocking ON blocking.pid = kl.pid
    
    UNION ALL
    
    SELECT
        lt.blocked_pid,
        blocking.pid,
        lt.blocked_user,
        blocking.usename,
        lt.depth + 1,
        lt.path || blocking.pid
    FROM lock_tree lt
    JOIN pg_locks bl ON bl.pid = lt.blocking_pid AND NOT bl.granted
    JOIN pg_locks kl ON kl.locktype = bl.locktype
        AND kl.database IS NOT DISTINCT FROM bl.database
        AND kl.relation IS NOT DISTINCT FROM bl.relation
        AND kl.pid != bl.pid AND kl.granted
    JOIN pg_stat_activity blocking ON blocking.pid = kl.pid
    WHERE NOT blocking.pid = ANY(lt.path)
      AND lt.depth < 10
)
SELECT
    repeat('  ', depth - 1) || blocking_pid::text AS tree,
    blocking_user,
    blocked_pid,
    blocked_user,
    depth
FROM lock_tree
ORDER BY path, depth;
