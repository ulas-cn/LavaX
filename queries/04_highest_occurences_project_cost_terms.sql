-- Purpose: Rank tables by project/cost term hits.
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

SELECT
  c.table_name,
  SUM(CASE WHEN LOWER(c.column_name) REGEXP @project_terms THEN 1 ELSE 0 END) AS project_count,
  SUM(CASE WHEN LOWER(c.column_name) REGEXP @cost_terms THEN 1 ELSE 0 END) AS cost_count,
  SUM(CASE WHEN LOWER(c.column_name) REGEXP @project_terms OR LOWER(c.column_name) REGEXP @cost_terms THEN 1 ELSE 0 END) AS total_count,
  GROUP_CONCAT(CASE WHEN LOWER(c.column_name) REGEXP @project_terms THEN c.column_name END
                ORDER BY c.column_name SEPARATOR ', ') AS project_columns,
  GROUP_CONCAT(CASE WHEN LOWER(c.column_name) REGEXP @cost_terms THEN c.column_name END
                ORDER BY c.column_name SEPARATOR ', ') AS cost_columns
FROM information_schema.columns c
WHERE c.table_schema = 'works4_lavax'
  AND (
    LOWER(c.column_name) REGEXP @project_terms
    OR LOWER(c.column_name) REGEXP @cost_terms
  )
GROUP BY c.table_schema, c.table_name
HAVING project_count > 0 OR cost_count > 0 
ORDER BY total_count DESC
LIMIT 20;
