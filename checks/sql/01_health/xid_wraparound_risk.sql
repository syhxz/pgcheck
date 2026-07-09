-- Check: Transaction ID Wraparound Risk
-- Description: Monitor XID age per database, detect wraparound danger
-- Threshold: >70% WARNING, >85% CRITICAL (of 2^31 = 2147483648)
-- Compatible: PG 14+

SELECT
    datname,
    age(datfrozenxid) AS xid_age,
    round(age(datfrozenxid)::numeric / 2147483648 * 100, 2) AS pct_used,
    CASE
        WHEN age(datfrozenxid) > 2147483648 * 0.85 THEN 'CRITICAL'
        WHEN age(datfrozenxid) > 2147483648 * 0.70 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_database
WHERE datallowconn
ORDER BY xid_age DESC;
