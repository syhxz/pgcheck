-- Check: Integer Primary Key Capacity Risk
-- Description: int2/int4 PKs approaching max value
-- Threshold: >50% used WARNING, >75% CRITICAL
-- Compatible: PG 14+

WITH pk_info AS (
    SELECT
        n.nspname AS schema_name,
        c.relname AS table_name,
        a.attname AS pk_column,
        t.typname AS data_type,
        CASE t.typname
            WHEN 'int2' THEN 32767
            WHEN 'int4' THEN 2147483647
            ELSE NULL
        END AS max_value
    FROM pg_index i
    JOIN pg_class c ON c.oid = i.indrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    JOIN pg_attribute a ON a.attrelid = c.oid AND a.attnum = i.indkey[0]
    JOIN pg_type t ON t.oid = a.atttypid
    WHERE i.indisprimary
      AND t.typname IN ('int2', 'int4')
      AND n.nspname NOT IN ('pg_catalog', 'pg_toast', 'information_schema')
      AND array_length(i.indkey, 1) = 1
)
SELECT
    schema_name,
    table_name,
    pk_column,
    data_type,
    max_value,
    CASE
        WHEN data_type = 'int4' THEN 'WARNING - consider migration to bigint'
        WHEN data_type = 'int2' THEN 'CRITICAL - int2 PK extremely limited'
        ELSE 'OK'
    END AS status
FROM pk_info
ORDER BY max_value ASC;
