-- Purpose: Split amounts by direct, distribution-mapped, and unmapped.
SELECT
  SUM(CASE WHEN fco.costobject_type = 'COSTCENTER' THEN b.net_amount ELSE 0 END) AS direct_costcenter_amount,
  SUM(CASE WHEN fco.costobject_type = 'COSTOBJECT'
            AND EXISTS (
              SELECT 1
              FROM works4_lavax.finance_costobject_distributions d
              JOIN works4_lavax.finance_costobjects dist
                ON dist.id = d.distribution_costobject_id
              WHERE d.finance_costobject_id = fco.id
                AND dist.costobject_type = 'COSTCENTER'
            )
       THEN b.net_amount ELSE 0 END) AS mapped_via_distribution_amount,
  SUM(CASE WHEN fco.costobject_type = 'COSTOBJECT'
            AND NOT EXISTS (
              SELECT 1
              FROM works4_lavax.finance_costobject_distributions d
              JOIN works4_lavax.finance_costobjects dist
                ON dist.id = d.distribution_costobject_id
              WHERE d.finance_costobject_id = fco.id
                AND dist.costobject_type = 'COSTCENTER'
            )
       THEN b.net_amount ELSE 0 END) AS unmapped_costobject_amount
FROM works4_lavax.billings b
JOIN works4_lavax.finance_costobjects fco
  ON fco.id = b.finance_costobject_id
WHERE b.deleted_at IS NULL
  AND b.net_amount IS NOT NULL
  AND b.billing_date IS NOT NULL;
