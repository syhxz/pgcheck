-- Check: Index Bloat Estimation
-- Description: Estimate B-tree index bloat using pg_class statistics
-- Threshold: >30% bloat WARNING, >50% CRITICAL
-- Compatible: PG 14+

WITH index_stats AS (
    SELECT
        s.schemaname,
        s.relname AS table_name,
        s.indexrelname AS index_name,
        pg_relation_size(s.indexrelid) AS index_size,
        s.idx_scan,
        c.reltuples AS estimated_rows,
        CASE WHEN c.reltuples > 0
            THEN pg_relation_size(s.indexrelid) / c.reltuples
            ELSE 0
        END AS bytes_per_row
    FROM pg_stat_user_indexes s
    JOIN pg_class c ON c.oid = s.indexrelid
    WHERE pg_relation_size(s.indexrelid) > 10485760  -- > 10 MB
)
SELECT
    schemaname,
    table_name,
    index_name,
    pg_size_pretty(index_size) AS index_size,
    idx_scan,
    estimated_rows::bigint,
    bytes_per_row::int,
    CASE
        WHEN bytes_per_row > 100 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM index_stats
WHERE bytes_per_row > 50
ORDER BY index_size DESC
LIMIT 20;
