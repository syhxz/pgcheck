-- Check: Temporary File Usage
-- Description: Databases with significant temp file usage (work_mem insufficient)
-- Threshold: >1GB total temp = WARNING, >10GB = CRITICAL
-- Compatible: PG 14+

SELECT
    datname,
    temp_files,
    pg_size_pretty(temp_bytes) AS temp_size,
    temp_bytes,
    CASE
        WHEN temp_bytes > 10737418240 THEN 'CRITICAL'
        WHEN temp_bytes > 1073741824 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_stat_database
WHERE temp_bytes > 0
ORDER BY temp_bytes DESC;
