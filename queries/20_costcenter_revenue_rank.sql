-- Purpose: Rank costcenters by net revenue.
SELECT
  fco.id AS costcenter_id,
  fco.costobject_number,
  fco.name,
  COUNT(b.id) AS billing_count,
  SUM(b.net_amount) AS revenue_net
FROM works4_lavax.billings b
JOIN works4_lavax.finance_costobjects fco
  ON b.finance_costobject_id = fco.id
WHERE fco.costobject_type = 'COSTCENTER'
  AND b.deleted_at IS NULL
  AND b.net_amount IS NOT NULL
  AND b.billing_date IS NOT NULL
GROUP BY fco.id, fco.costobject_number, fco.name
ORDER BY revenue_net DESC;
