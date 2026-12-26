---q07: utilization trend(Is a customer's credit utilization rising or falling,
------- and does that relate to default? Utilization is the bill divided by the credit limit.

WITH monthly AS (
  -- utilization for every customer and month
     SELECT b.customer_id, b.month_index, 1.0 * b.bill_amt / c.limit_bal AS utilization
     FROM billing_history b
     JOIN customers c ON c.customer_id = b.customer_id
),changes AS (
     --change in utilization compared with the month before 
	 SELECT customer_id, month_index, utilization,
	        utilization - LAG(utilization) OVER(PARTITION BY customer_id ORDER BY month_index DESC) AS util_change
	 FROM monthly
), latest AS (
    -- keep September only and label the trend
   SELECT ch.customer_id, ch.util_change, c.default_next_month,
          CASE WHEN ch.util_change > 0.05 THEN 'Rising'
		       WHEN ch.util_change < -0.05 THEN 'Falling'
			   ELSE 'Flat' END AS utilization_trend
	FROM changes ch
    JOIN customers c ON c.customer_id = ch.customer_id
    WHERE ch.month_index = 1
)
SELECT utilization_trend,
       COUNT(*) AS customers,
	   SUM(default_next_month) AS defaults,
	   ROUND(100.0 * AVG(default_next_month),2) AS default_rate_pct
FROM latest
GROUP BY utilization_trend
ORDER BY utilization_trend;
	   
	 
	 
     
		     
	   

	   