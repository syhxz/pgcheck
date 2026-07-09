-- Check: Top SQL by Total Execution Time
-- Description: Top 10 most time-consuming queries from pg_stat_statements
-- Threshold: Informational (requires pg_stat_statements extension)
-- Compatible: PG 14+

SELECT
    queryid,
    calls,
    round(total_exec_time::numeric, 2) AS total_ms,
    round(mean_exec_time::numeric, 2) AS avg_ms,
    round(((total_exec_time / sum(total_exec_time) OVER()) * 100)::numeric, 2) AS pct_total,
    rows,
    left(query, 120) AS query_preview
FROM pg_stat_statements
WHERE userid != 10  -- exclude postgres superuser background
ORDER BY total_exec_time DESC
LIMIT 10;
