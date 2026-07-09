-- Check: Streaming Replication Status
-- Description: Physical replication status from pg_stat_replication
-- Threshold: No replication entries when expected = WARNING
-- Compatible: PG 14+

SELECT
    client_addr,
    usename,
    application_name,
    state,
    sync_state,
    sent_lsn,
    write_lsn,
    flush_lsn,
    replay_lsn,
    pg_size_pretty(pg_wal_lsn_diff(sent_lsn, replay_lsn)) AS replay_lag_bytes,
    write_lag,
    flush_lag,
    replay_lag,
    CASE
        WHEN state != 'streaming' THEN 'CRITICAL'
        WHEN pg_wal_lsn_diff(sent_lsn, replay_lsn) > 1073741824 THEN 'CRITICAL'
        WHEN pg_wal_lsn_diff(sent_lsn, replay_lsn) > 104857600 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_stat_replication
ORDER BY client_addr;
