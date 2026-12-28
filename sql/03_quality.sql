SELECT quality, status, count(*) AS row_count
FROM audited GROUP BY quality, status ORDER BY quality, status;
