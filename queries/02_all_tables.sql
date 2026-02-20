-- Purpose: Table sizes and row counts for prioritization.
SELECT 
    table_name,
    table_rows AS row_count,
    ROUND(data_length / 1024 / 1024, 2) AS data_size_mb
FROM information_schema.tables
WHERE table_schema = 'works4_lavax'
ORDER BY row_count DESC;
