-- Check: Critical PostgreSQL Settings
-- Description: Verify essential safety and performance parameters
-- Threshold: fsync=off or wal_level=minimal = CRITICAL
-- Compatible: PG 14+

SELECT
    name,
    setting,
    CASE
        WHEN name = 'fsync' AND setting = 'off' THEN 'CRITICAL'
        WHEN name = 'synchronous_commit' AND setting = 'off' THEN 'WARNING'
        WHEN name = 'wal_level' AND setting = 'minimal' THEN 'CRITICAL'
        WHEN name = 'archive_mode' AND setting = 'off' THEN 'WARNING'
        WHEN name = 'max_wal_senders' AND setting::int = 0 THEN 'WARNING'
        ELSE 'OK'
    END AS status,
    short_desc
FROM pg_settings
WHERE name IN (
    'fsync', 'synchronous_commit', 'wal_level', 'archive_mode',
    'max_wal_senders', 'hot_standby', 'huge_pages',
    'shared_preload_libraries', 'track_io_timing'
)
ORDER BY name;
