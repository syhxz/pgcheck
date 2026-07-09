-- Check: Top 20 Largest Indexes
-- Description: Indexes consuming the most disk space
-- Threshold: Informational
-- Compatible: PG 14+

SELECT
    s.schemaname,
    s.relname AS table_name,
    s.indexrelname AS index_name,
    pg_size_pretty(pg_relation_size(s.indexrelid)) AS index_size,
    s.idx_scan,
    CASE WHEN s.idx_scan = 0 THEN 'UNUSED' ELSE 'ACTIVE' END AS usage
FROM pg_stat_user_indexes s
ORDER BY pg_relation_size(s.indexrelid) DESC
LIMIT 20;
