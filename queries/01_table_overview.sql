-- Purpose: High-level table counts (filled/empty/views).
SELECT
    COUNT(*) AS my_total_objects,
    SUM(CASE WHEN table_rows = 0 THEN 1 ELSE 0 END) AS empty_tables,
    SUM(CASE WHEN table_rows > 0 THEN 1 ELSE 0 END) AS filled_tables,
    SUM(CASE WHEN table_type = 'VIEW' THEN 1 ELSE 0 END) AS all_views
FROM information_schema.tables
WHERE table_schema NOT IN ('information_schema', 'mysql', 'performance_schema', 'sys'); -- Excluding metadata