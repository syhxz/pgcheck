-- Check: Unused Indexes
-- Description: Indexes that have never been scanned (wasted space + write overhead)
-- Threshold: idx_scan=0 and size > 1MB = WARNING
-- Compatible: PG 14+

SELECT
    s.schemaname,
    s.relname AS table_name,
    s.indexrelname AS index_name,
    s.idx_scan,
    pg_size_pretty(pg_relation_size(s.indexrelid)) AS index_size,
    pg_relation_size(s.indexrelid) AS index_bytes
FROM pg_stat_user_indexes s
WHERE s.idx_scan = 0
  AND pg_relation_size(s.indexrelid) > 1048576  -- > 1 MB
  AND NOT EXISTS (
      SELECT 1 FROM pg_constraint c
      WHERE c.conindid = s.indexrelid
  )
ORDER BY pg_relation_size(s.indexrelid) DESC
LIMIT 20;
