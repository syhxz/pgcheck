-- Check: Replication Slot Lag
-- Description: WAL retained by each slot (potential disk exhaustion)
-- Threshold: >10GB WARNING, >50GB CRITICAL
-- Compatible: PG 14+

SELECT
    slot_name,
    slot_type,
    active,
    pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn)) AS retained_wal,
    pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn) AS retained_bytes,
    CASE
        WHEN pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn) > 53687091200 THEN 'CRITICAL'
        WHEN pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn) > 10737418240 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_replication_slots
WHERE restart_lsn IS NOT NULL
ORDER BY pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn) DESC;
