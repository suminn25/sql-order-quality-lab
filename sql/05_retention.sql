WITH active AS (
    SELECT DISTINCT buyer, month FROM paid
), cohorts AS (
    SELECT buyer, min(month) AS cohort FROM active GROUP BY buyer
)
SELECT c.cohort, count(*) AS cohort_size,
       CASE WHEN c.cohort < :last_month THEN count(a.buyer) END AS next_month_buyers,
       CASE WHEN c.cohort < :last_month THEN round(100.0*count(a.buyer)/count(*),2) END AS retention_pct
FROM cohorts c LEFT JOIN active a
  ON a.buyer=c.buyer AND a.month=strftime('%Y-%m', c.cohort || '-01','+1 month')
GROUP BY c.cohort ORDER BY c.cohort;
