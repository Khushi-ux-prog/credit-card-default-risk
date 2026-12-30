-- q04: rolling 3-month and 6-month delinquency severity (sum of overdue months)
-- Takes the latest month for each customer, groups them into severity bands, shows default rate per band

-- rolling: add up overdue months over the last 3 and over the last 6 months, for every customer and month
WITH rolling AS (
    SELECT customer_id, month_index,
          SUM(delay_months) OVER (PARTITION BY customer_id ORDER BY month_index DESC
		                         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS severity_3m,
		  SUM(delay_months) OVER (PARTITION BY customer_id ORDER BY month_index DESC
                                 ROWS BETWEEN 5 PRECEDING AND CURRENT ROW) AS severity_6m
	FROM repayment_status
--- latest: keep only September (month_index = 1), one row per customer
),latest AS (
   SELECT customer_id, severity_3m, severity_6m
  FROM rolling
 WHERE month_index = 1
-- banded: group the 6-month severity into bands and add the default flag
), banded AS (
  SELECT l.customer_id, c.default_next_month,
        CASE WHEN l.severity_6m = 0 THEN '1: none'
	         WHEN l.severity_6m <= 2 THEN '2: 1-2'
			 WHEN l.severity_6m <= 5 THEN '3: 3-5'
		     WHEN l.severity_6m <= 11 THEN '4: 6-11'
		     ELSE '5: 12+' END AS severity_band
  FROM latest l
  JOIN customers c ON c.customer_id = l.customer_id
)
SELECT severity_band,
       COUNT(*) AS customers,
	   SUM(default_next_month) AS defaults,
       ROUND(100.0 * AVG(default_next_month), 2) AS default_rate_pct
FROM banded
GROUP BY severity_band
ORDER BY severity_band;	   
							   
