-- Purpose: Count costobject types.
SELECT costobject_type, COUNT(*) AS cnt
FROM works4_lavax.finance_costobjects
GROUP BY costobject_type
ORDER BY cnt DESC;
