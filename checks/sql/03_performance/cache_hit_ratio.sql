-- Check: Buffer Cache Hit Ratio
-- Description: shared_buffers hit ratio (heap + index)
-- Threshold: <99% WARNING, <95% CRITICAL
-- Compatible: PG 14+

SELECT
    'heap' AS type,
    sum(heap_blks_hit) AS hits,
    sum(heap_blks_read) AS reads,
    round(sum(heap_blks_hit) * 100.0 / nullif(sum(heap_blks_hit) + sum(heap_blks_read), 0), 2) AS hit_ratio,
    CASE
        WHEN sum(heap_blks_hit) * 100.0 / nullif(sum(heap_blks_hit) + sum(heap_blks_read), 0) < 95 THEN 'CRITICAL'
        WHEN sum(heap_blks_hit) * 100.0 / nullif(sum(heap_blks_hit) + sum(heap_blks_read), 0) < 99 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_statio_user_tables
UNION ALL
SELECT
    'index' AS type,
    sum(idx_blks_hit) AS hits,
    sum(idx_blks_read) AS reads,
    round(sum(idx_blks_hit) * 100.0 / nullif(sum(idx_blks_hit) + sum(idx_blks_read), 0), 2) AS hit_ratio,
    CASE
        WHEN sum(idx_blks_hit) * 100.0 / nullif(sum(idx_blks_hit) + sum(idx_blks_read), 0) < 95 THEN 'CRITICAL'
        WHEN sum(idx_blks_hit) * 100.0 / nullif(sum(idx_blks_hit) + sum(idx_blks_read), 0) < 99 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_statio_user_indexes;
