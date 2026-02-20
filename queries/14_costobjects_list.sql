-- Purpose: Full list of costobjects with key fields.
SELECT id, costobject_type, costobject_number, name, is_distribution_costcenter
FROM works4_lavax.finance_costobjects
ORDER BY id;
