-- Check: MultiXactId Wraparound Risk
-- Description: Monitor MultiXactId age per database
-- Threshold: >70% WARNING, >85% CRITICAL
-- Compatible: PG 14+

SELECT
    datname,
    age(datminmxid) AS mxid_age,
    round(age(datminmxid)::numeric / 2147483648 * 100, 2) AS pct_used,
    CASE
        WHEN age(datminmxid) = 2147483647 THEN 'FROZEN'
        WHEN age(datminmxid) > 2147483648 * 0.85 THEN 'CRITICAL'
        WHEN age(datminmxid) > 2147483648 * 0.70 THEN 'WARNING'
        ELSE 'OK'
    END AS status
FROM pg_database
WHERE datallowconn
ORDER BY mxid_age DESC;
