-- Purpose: Final mapping of billings to costcenters with precedence rules.
WITH base AS (
  SELECT
    b.id,
    b.finance_costobject_id,
    b.billing_date,
    b.net_amount,
    b.gross_amount,
    b.billed_amount_net,
    b.paid_amount
  FROM works4_lavax.billings b
  WHERE b.deleted_at IS NULL
    AND b.billing_date IS NOT NULL
    AND (
      b.net_amount IS NOT NULL
      OR b.gross_amount IS NOT NULL
      OR b.billed_amount_net IS NOT NULL
      OR b.paid_amount IS NOT NULL
    )
),
pos_counts AS (
  SELECT bp.billing_id, COUNT(*) AS pos_cnt
  FROM works4_lavax.billing_positions bp
  WHERE bp.deleted_at IS NULL
  GROUP BY bp.billing_id
),
pos_costobj_counts AS (
  SELECT bpc.billing_position_id, COUNT(*) AS costobj_cnt
  FROM works4_lavax.billing_position_costobjects bpc
  GROUP BY bpc.billing_position_id
),
pos_cc AS (
  SELECT
    b.id AS billing_id,
    COALESCE(cc_direct.id, cc_parent.id) AS costcenter_id,
    b.net_amount / NULLIF(pc.pos_cnt, 0) / NULLIF(pcc.costobj_cnt, 0) AS net_amount,
    b.gross_amount / NULLIF(pc.pos_cnt, 0) / NULLIF(pcc.costobj_cnt, 0) AS gross_amount,
    b.billed_amount_net / NULLIF(pc.pos_cnt, 0) / NULLIF(pcc.costobj_cnt, 0) AS billed_amount_net,
    b.paid_amount / NULLIF(pc.pos_cnt, 0) / NULLIF(pcc.costobj_cnt, 0) AS paid_amount,
    b.billing_date
  FROM base b
  JOIN works4_lavax.billing_positions bp
    ON bp.billing_id = b.id AND bp.deleted_at IS NULL
  JOIN pos_counts pc ON pc.billing_id = b.id
  JOIN works4_lavax.billing_position_costobjects bpc
    ON bpc.billing_position_id = bp.id
  JOIN pos_costobj_counts pcc
    ON pcc.billing_position_id = bp.id
  JOIN works4_lavax.finance_costobjects fco
    ON fco.id = bpc.costobject_id
  LEFT JOIN works4_lavax.finance_costobjects cc_direct
    ON cc_direct.id = fco.id AND cc_direct.costobject_type = 'COSTCENTER'
  LEFT JOIN works4_lavax.finance_costobjects cc_parent
    ON cc_parent.id = fco.finance_costobject_id AND cc_parent.costobject_type = 'COSTCENTER'
  WHERE cc_direct.id IS NOT NULL OR cc_parent.id IS NOT NULL
),
fallback_direct AS (
  SELECT
    b.id AS billing_id,
    COALESCE(cc_direct.id, cc_parent.id) AS costcenter_id,
    b.net_amount,
    b.gross_amount,
    b.billed_amount_net,
    b.paid_amount,
    b.billing_date
  FROM base b
  JOIN works4_lavax.finance_costobjects fco
    ON fco.id = b.finance_costobject_id
  LEFT JOIN works4_lavax.finance_costobjects cc_direct
    ON cc_direct.id = fco.id AND cc_direct.costobject_type = 'COSTCENTER'
  LEFT JOIN works4_lavax.finance_costobjects cc_parent
    ON cc_parent.id = fco.finance_costobject_id AND cc_parent.costobject_type = 'COSTCENTER'
  WHERE (cc_direct.id IS NOT NULL OR cc_parent.id IS NOT NULL)
    AND NOT EXISTS (
      SELECT 1 FROM works4_lavax.billing_positions bp
      WHERE bp.billing_id = b.id AND bp.deleted_at IS NULL
    )
),
dist_totals AS (
  SELECT finance_costobject_id, SUM(distribution_value) AS total_value
  FROM works4_lavax.finance_costobject_distributions
  GROUP BY finance_costobject_id
),
fallback_dist AS (
  SELECT
    b.id AS billing_id,
    dist.id AS costcenter_id,
    b.net_amount * (d.distribution_value / NULLIF(t.total_value, 0)) AS net_amount,
    b.gross_amount * (d.distribution_value / NULLIF(t.total_value, 0)) AS gross_amount,
    b.billed_amount_net * (d.distribution_value / NULLIF(t.total_value, 0)) AS billed_amount_net,
    b.paid_amount * (d.distribution_value / NULLIF(t.total_value, 0)) AS paid_amount,
    b.billing_date
  FROM base b
  JOIN works4_lavax.finance_costobjects fco
    ON fco.id = b.finance_costobject_id
  JOIN works4_lavax.finance_costobject_distributions d
    ON d.finance_costobject_id = fco.id
  JOIN dist_totals t
    ON t.finance_costobject_id = d.finance_costobject_id
  JOIN works4_lavax.finance_costobjects dist
    ON dist.id = d.distribution_costobject_id
   AND dist.costobject_type = 'COSTCENTER'
  WHERE NOT EXISTS (
    SELECT 1 FROM works4_lavax.billing_positions bp
    WHERE bp.billing_id = b.id AND bp.deleted_at IS NULL
  )
),
mapped AS (
  SELECT * FROM pos_cc
  UNION ALL
  SELECT * FROM fallback_direct
  UNION ALL
  SELECT * FROM fallback_dist
)
SELECT
  cc.id AS costcenter_id,
  cc.costobject_number,
  cc.name,
  COUNT(m.billing_id) AS billing_count,
  SUM(m.net_amount) AS net_amount_total,
  SUM(m.gross_amount) AS gross_amount_total,
  SUM(m.billed_amount_net) AS billed_amount_net_total,
  SUM(m.paid_amount) AS paid_amount_total
FROM mapped m
JOIN works4_lavax.finance_costobjects cc
  ON cc.id = m.costcenter_id
GROUP BY cc.id, cc.costobject_number, cc.name
ORDER BY net_amount_total DESC;
