-- Check: Sequence Exhaustion Risk
-- Description: Check sequences approaching their max value
-- Threshold: >75% used CRITICAL, >50% WARNING
-- Compatible: PG 14+

SELECT
    schemaname,
    sequencename,
    last_value,
    max_value,
    round(last_value * 100.0 / max_value, 2) AS pct_used,
    CASE
        WHEN last_value * 100.0 / max_value > 75 THEN 'CRITICAL'
        WHEN last_value * 100.0 / max_value > 50 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_sequences
WHERE max_value > 0
  AND last_value IS NOT NULL
  AND last_value * 100.0 / max_value > 30
ORDER BY pct_used DESC;
