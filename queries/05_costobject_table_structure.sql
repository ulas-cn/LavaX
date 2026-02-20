-- Purpose: Schema of core costobject tables.
SELECT table_name, column_name, data_type, column_key, is_nullable
FROM information_schema.columns
WHERE table_schema = 'works4_lavax'
  AND table_name IN ('finance_costobjects', 'stocks')
ORDER BY table_name, ordinal_position;
