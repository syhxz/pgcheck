-- Check: Database Size
-- Description: Size of each database
-- Threshold: Informational
-- Compatible: PG 14+

SELECT
    datname,
    pg_size_pretty(pg_database_size(datname)) AS size,
    pg_database_size(datname) AS size_bytes
FROM pg_database
WHERE datname NOT LIKE 'template%'
ORDER BY pg_database_size(datname) DESC;
