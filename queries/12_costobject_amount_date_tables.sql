-- Purpose: Identify tables with costobject keys + amount/date columns.
SELECT
  t.table_name,
  t.table_rows AS row_count,
  SUM(LOWER(c.column_name) REGEXP 'finance_costobject_id|costobject_id|costcenter_id|costcentre_id|kostenstelle|kostl|prctr|profitcenter') AS costobject_cols,
  SUM(LOWER(c.column_name) REGEXP '(amount|amt|value|val|price|prc|rate|fee|charge|net|gross|total|sum|betrag|wert|umsatz|erloes|erl|revenue|sales|billing|invoice|netto|brutto|netwr|wrbtr|dmbtr|brtwr)'
      AND c.data_type IN ('decimal','numeric','int','bigint','float','double')) AS amount_cols,
  SUM(c.data_type IN ('date','datetime','timestamp')) AS date_cols,
  GROUP_CONCAT(DISTINCT CASE
      WHEN LOWER(c.column_name) REGEXP 'finance_costobject_id|costobject_id|costcenter_id|costcentre_id|kostenstelle|kostl|prctr|profitcenter'
      THEN CONCAT(c.column_name, ' [', c.data_type, ']')
  END ORDER BY c.column_name SEPARATOR ', ') AS costobject_columns,
  GROUP_CONCAT(DISTINCT CASE
      WHEN LOWER(c.column_name) REGEXP '(amount|amt|value|val|price|prc|rate|fee|charge|net|gross|total|sum|betrag|wert|umsatz|erloes|erl|revenue|sales|billing|invoice|netto|brutto|netwr|wrbtr|dmbtr|brtwr)'
       AND c.data_type IN ('decimal','numeric','int','bigint','float','double')
      THEN CONCAT(c.column_name, ' [', c.data_type, ']')
  END ORDER BY c.column_name SEPARATOR ', ') AS amount_columns,
  GROUP_CONCAT(DISTINCT CASE
      WHEN c.data_type IN ('date','datetime','timestamp')
      THEN CONCAT(c.column_name, ' [', c.data_type, ']')
  END ORDER BY c.column_name SEPARATOR ', ') AS date_columns
FROM information_schema.columns c
JOIN information_schema.tables t
  ON t.table_schema = c.table_schema
 AND t.table_name = c.table_name
WHERE c.table_schema = 'works4_lavax'
  AND t.table_type = 'BASE TABLE'
  AND t.table_rows > 0
GROUP BY t.table_name, t.table_rows
HAVING costobject_cols > 0 AND amount_cols > 0
ORDER BY t.table_rows DESC, amount_cols DESC;
