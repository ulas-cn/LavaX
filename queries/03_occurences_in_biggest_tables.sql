-- Purpose: Term scan across largest tables for project/cost hints.

SET @project_terms = '(
  proj|projekt|project|prj|prj_id|prjid|
  psp|pspnr|wbs|wbse|psphi|prps|
  aufnr|auftrag|order|work|task|activity|actv
)';

SET @cost_terms = '(
  cost|kosten|cst|amt|amount|value|val|price|prc|rate|fee|charge|expense|exp|
  budget|budg|plan|actual|ist|soll|kalk|kalku|
  betrag|sum|total|net|gross|netto|brutto|
  waehr|waers|curr|currency|kto|konto|kostl|kstar|kokrs|prctr|profit|center
)';

WITH top_tables AS (
    SELECT 
        table_name, 
        table_rows AS row_count
    FROM information_schema.tables
    WHERE table_schema = 'works4_lavax'
    ORDER BY table_rows DESC
    LIMIT 30
)
SELECT
    c.table_name,
    -- Count Project Terms
    SUM(CASE WHEN LOWER(c.column_name) REGEXP @project_terms THEN 1 ELSE 0 END) AS project_count,
    -- Count Cost Terms
    SUM(CASE WHEN LOWER(c.column_name) REGEXP @cost_terms THEN 1 ELSE 0 END) AS cost_count,
    -- Total for Sorting
    SUM(CASE WHEN LOWER(c.column_name) REGEXP @project_terms OR LOWER(c.column_name) REGEXP @cost_terms THEN 1 ELSE 0 END) AS total_count,
    GROUP_CONCAT(CASE WHEN LOWER(c.column_name) REGEXP @project_terms THEN c.column_name END
                ORDER BY c.column_name SEPARATOR ', ') AS project_columns,
    GROUP_CONCAT(CASE WHEN LOWER(c.column_name) REGEXP @cost_terms THEN c.column_name END
                ORDER BY c.column_name SEPARATOR ', ') AS cost_columns
FROM information_schema.columns c
-- This JOIN is the key fix. We filter 'columns' by joining against our 'top_20' list.
INNER JOIN top_tables t ON c.table_name = t.table_name

WHERE c.table_schema = 'works4_lavax'
GROUP BY c.table_schema, c.table_name
ORDER BY t.row_count DESC;
