-- Check: Duplicate Indexes
-- Description: Find indexes with identical column definitions (redundant)
-- Threshold: Any duplicates = WARNING
-- Compatible: PG 14+

SELECT
    n.nspname AS schema_name,
    ct.relname AS table_name,
    ci1.relname AS index1,
    ci2.relname AS index2,
    pg_size_pretty(pg_relation_size(i1.indexrelid)) AS index1_size,
    pg_size_pretty(pg_relation_size(i2.indexrelid)) AS index2_size,
    'WARNING' AS status
FROM pg_index i1
JOIN pg_index i2 ON i1.indrelid = i2.indrelid
    AND i1.indexrelid < i2.indexrelid
    AND i1.indkey = i2.indkey
JOIN pg_class ct ON ct.oid = i1.indrelid
JOIN pg_class ci1 ON ci1.oid = i1.indexrelid
JOIN pg_class ci2 ON ci2.oid = i2.indexrelid
JOIN pg_namespace n ON n.oid = ct.relnamespace
WHERE n.nspname NOT IN ('pg_catalog', 'pg_toast')
ORDER BY pg_relation_size(i1.indexrelid) + pg_relation_size(i2.indexrelid) DESC;
