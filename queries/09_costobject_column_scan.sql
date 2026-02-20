-- Purpose: Column-name scan for costobject/costcenter/profitcenter patterns.
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'works4_lavax'
  AND LOWER(column_name) REGEXP 'costobject|costcenter|kosten|kostl|kost|prctr|profitcenter|profit_center|kokrs|kstar'
ORDER BY table_name, column_name;
