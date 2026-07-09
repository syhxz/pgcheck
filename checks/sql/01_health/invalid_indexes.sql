-- Check: Invalid Indexes
-- Description: Find indexes in invalid state (indisvalid = false)
-- Threshold: Any invalid index = CRITICAL
-- Compatible: PG 14+

SELECT
    n.nspname AS schema_name,
    c.relname AS table_name,
    i.relname AS index_name,
    'CRITICAL' AS status
FROM pg_index x
JOIN pg_class c ON c.oid = x.indrelid
JOIN pg_class i ON i.oid = x.indexrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE NOT x.indisvalid
  AND n.nspname NOT IN ('pg_catalog', 'pg_toast')
ORDER BY n.nspname, c.relname;
