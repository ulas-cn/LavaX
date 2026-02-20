-- Purpose: Coverage of monetary fields in billings.
SELECT
  COUNT(*) AS rows_total,
  SUM(net_amount) AS net_amount_sum, COUNT(net_amount) AS net_amount_cnt,
  SUM(gross_amount) AS gross_amount_sum, COUNT(gross_amount) AS gross_amount_cnt,
  SUM(billed_amount_net) AS billed_amount_net_sum, COUNT(billed_amount_net) AS billed_amount_net_cnt,
  SUM(paid_amount) AS paid_amount_sum, COUNT(paid_amount) AS paid_amount_cnt
FROM works4_lavax.billings
WHERE finance_costobject_id IS NOT NULL;
