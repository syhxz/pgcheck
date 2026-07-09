-- Check: WAL Archiver Status
-- Description: WAL archiving health and failure detection
-- Threshold: failed_count > 0 = WARNING, last_failed recent = CRITICAL
-- Compatible: PG 14+

SELECT
    archived_count,
    failed_count,
    last_archived_wal,
    last_archived_time,
    last_failed_wal,
    last_failed_time,
    stats_reset,
    CASE
        WHEN failed_count > 0 AND last_failed_time > now() - interval '1 hour' THEN 'CRITICAL'
        WHEN failed_count > 0 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_stat_archiver;
