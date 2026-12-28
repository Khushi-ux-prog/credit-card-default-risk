---q08: assemble the model table, one row per customer 

WITH status_wide AS (
   --turn the 6 monthly statuses rows into 6 columns
   SELECT customer_id,
          MAX(CASE WHEN month_index = 1 THEN pay_status END) AS pay_1,
		  MAX(CASE WHEN month_index = 2 THEN pay_status END) AS pay_2,
		  MAX(CASE WHEN month_index = 3 THEN pay_status END) AS pay_3,
		  MAX(CASE WHEN month_index = 4 THEN pay_status END) AS pay_4,
		  MAX(CASE WHEN month_index = 5 THEN pay_status END) AS pay_5,
		  MAX(CASE WHEN month_index = 6 THEN pay_status END) AS pay_6
   FROM repayment_status
   GROUP BY customer_id
), billing_wide AS (
   --the same for bills and payments
   SELECT customer_id,
          MAX(CASE WHEN month_index = 1 THEN bill_amt END) AS bill_amt1,
	      MAX(CASE WHEN month_index = 2 THEN bill_amt END) AS bill_amt2,
		  MAX(CASE WHEN month_index = 3 THEN bill_amt END) AS bill_amt3,
		  MAX(CASE WHEN month_index = 4 THEN bill_amt END) AS bill_amt4,
		  MAX(CASE WHEN month_index = 5 THEN bill_amt END) AS bill_amt5,
		  MAX(CASE WHEN month_index = 6 THEN bill_amt END) AS bill_amt6,
		  MAX(CASE WHEN month_index = 1 THEN pay_amt END) AS pay_amt1,
		  MAX(CASE WHEN month_index = 2 THEN pay_amt END) AS pay_amt2,
		  MAX(CASE WHEN month_index = 3 THEN pay_amt END) AS pay_amt3,
		  MAX(CASE WHEN month_index = 4 THEN pay_amt END) AS pay_amt4,
		  MAX(CASE WHEN month_index = 5 THEN pay_amt END) AS pay_amt5,
		  MAX(CASE WHEN month_index = 6 THEN pay_amt END) AS pay_amt6
   FROM billing_history
   GROUP BY customer_id  
)
SELECT c.customer_id, c.default_next_month, c.limit_bal, c.age, c.education, c.marriage,
       s.pay_1, s.pay_2, s.pay_3, s.pay_4, s.pay_5, s.pay_6,
	   b.bill_amt1, b.bill_amt2, b.bill_amt3, b.bill_amt4, b.bill_amt5, b.bill_amt6,
	   b.pay_amt1, b.pay_amt2, b.pay_amt3, b.pay_amt4, b.pay_amt5, b.pay_amt6,
	   f.util_avg_6m, f.util_max_6m, f.util_trend,
	   f.pay_ratio_1, f.pay_ratio_2, f.pay_ratio_3, f.pay_ratio_4, f.pay_ratio_5,
	   f.months_delayed_6m, f.max_delay_6m, f.recent_delay, f.delay_streak
FROM customers c
JOIN status_wide s ON s.customer_id = c.customer_id
JOIN billing_wide b ON b.customer_id = c.customer_id
JOIN customer_features f ON f.customer_id = c.customer_id
ORDER BY c.customer_id;
	   
		  