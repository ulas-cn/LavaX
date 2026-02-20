-- Purpose: Coverage of date fields in billings.
SELECT
  COUNT(billing_date) AS billing_date_cnt,
  COUNT(booking_date) AS booking_date_cnt,
  COUNT(service_period_from) AS service_from_cnt,
  COUNT(service_period_to) AS service_to_cnt
FROM works4_lavax.billings;
