-- Purpose: Active costcenters (not deleted).
SELECT
  id AS costcenter_id,
  costobject_number,
  name,
  costobject_type,
  is_distribution_costcenter
FROM works4_lavax.finance_costobjects
WHERE costobject_type = 'COSTCENTER'
  AND deleted_at IS NULL
ORDER BY costobject_number, id;
