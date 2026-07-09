-- Check: Checkpoint Statistics
-- Description: Background writer and checkpoint frequency
-- Threshold: checkpoints_timed < checkpoints_req = WARNING (too frequent requested checkpoints)
-- Compatible: PG 14+ (uses pg_stat_checkpointer for PG 17+, pg_stat_bgwriter for PG 14-16)

-- For PG 14-16:
SELECT
    checkpoints_timed,
    checkpoints_req,
    round((checkpoint_write_time / 1000.0)::numeric, 2) AS write_time_sec,
    round((checkpoint_sync_time / 1000.0)::numeric, 2) AS sync_time_sec,
    buffers_checkpoint,
    buffers_clean,
    maxwritten_clean,
    buffers_backend,
    CASE
        WHEN checkpoints_req > checkpoints_timed THEN 'WARNING'
        WHEN maxwritten_clean > 0 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_stat_bgwriter;
