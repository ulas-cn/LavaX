-- Purpose: Identify tables with amount + date columns.
SELECT
  t.table_name,
  t.table_rows AS row_count,
  SUM(LOWER(c.column_name) REGEXP '(^|_)(amount|amt|value|val|price|prc|rate|fee|charge|net|gross|total|sum|betrag|wert|umsatz|erloes|erl|revenue|sales|billing|invoice|netto|brutto|netwr|wrbtr|dmbtr|brtwr)($|_)'
      AND c.data_type IN ('decimal','numeric','int','bigint','float','double')) AS amount_cols,
  SUM(LOWER(c.column_name) REGEXP '(^|_)(date|datum|posting|buch|beleg|doc|invoice|bill|created|updated|time|period|year|month)($|_)'
      AND c.data_type IN ('date','datetime','timestamp')) AS date_cols,
  GROUP_CONCAT(CASE
      WHEN LOWER(c.column_name) REGEXP '(^|_)(amount|amt|value|val|price|prc|rate|fee|charge|net|gross|total|sum|betrag|wert|umsatz|erloes|erl|revenue|sales|billing|invoice|netto|brutto|netwr|wrbtr|dmbtr|brtwr)($|_)'
       AND c.data_type IN ('decimal','numeric','int','bigint','float','double')
      THEN CONCAT(c.column_name, ' [', c.data_type, ']')
    END ORDER BY c.column_name SEPARATOR ', ') AS amount_columns,
  GROUP_CONCAT(CASE
      WHEN LOWER(c.column_name) REGEXP '(^|_)(date|datum|posting|buch|beleg|doc|invoice|bill|created|updated|time|period|year|month)($|_)'
       AND c.data_type IN ('date','datetime','timestamp')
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
HAVING amount_cols > 0
ORDER BY t.table_rows DESC, amount_cols DESC;
