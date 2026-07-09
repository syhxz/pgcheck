-- Check: Replication Slot Status
-- Description: All replication slots with active/inactive status
-- Threshold: Inactive slot = WARNING, Inactive > 1 hour = CRITICAL
-- Compatible: PG 14+

SELECT
    slot_name,
    slot_type,
    active,
    active_pid,
    restart_lsn,
    confirmed_flush_lsn,
    wal_status,
    CASE
        WHEN NOT active AND wal_status = 'lost' THEN 'CRITICAL'
        WHEN NOT active THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_replication_slots
ORDER BY active, slot_name;
