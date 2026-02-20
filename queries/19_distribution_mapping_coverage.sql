-- Purpose: Distribution mapping presence and costcenter targeting.
SELECT
  COUNT(*) AS total_billings,
  SUM(fco.distribution_costobject_id IS NOT NULL) AS with_distribution,
  SUM(dist.costobject_type = 'COSTCENTER') AS distribution_to_costcenter
FROM works4_lavax.billings b
JOIN works4_lavax.finance_costobjects fco
  ON b.finance_costobject_id = fco.id
LEFT JOIN works4_lavax.finance_costobjects dist
  ON dist.id = fco.distribution_costobject_id;
