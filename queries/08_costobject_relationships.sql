-- Purpose: Foreign keys referencing finance_costobjects or costcenter-like fields.
SELECT table_name, column_name, referenced_table_name, referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema = 'works4_lavax'
  AND referenced_table_name IS NOT NULL
  AND (
    referenced_table_name = 'finance_costobjects'
    OR column_name LIKE '%costobject%'
    OR column_name LIKE '%costcenter%'
  )
ORDER BY table_name, column_name;
