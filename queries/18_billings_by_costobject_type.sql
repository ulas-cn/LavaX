-- Purpose: Billings volume by costobject type.
SELECT fco.costobject_type, COUNT(*) AS cnt
FROM works4_lavax.billings b
JOIN works4_lavax.finance_costobjects fco
  ON b.finance_costobject_id = fco.id
GROUP BY fco.costobject_type
ORDER BY cnt DESC;
