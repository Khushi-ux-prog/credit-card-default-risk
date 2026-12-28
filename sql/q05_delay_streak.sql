---q05: delay streak
---how many months in a row has each customer been overdue, counting back from September

  --flagged: running count of "not late" months, starting from September
WITH flagged AS (
    SELECT customer_id, month_index, delay_months,
           SUM( CASE WHEN delay_months = 0 THEN 1 ELSE 0 END) OVER(
		      PARTITION BY customer_id ORDER BY month_index ASC
			  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS not_late_so_far
	FROM repayment_status),

  -- streaks: while that count is still 0, the customer is still in the unbroken late streak
  streaks AS (
    SELECT customer_id, SUM( CASE WHEN not_late_so_far = 0 THEN 1 ELSE 0 END) AS delay_streak
    FROM flagged 
    GROUP BY customer_id)
SELECT s.delay_streak, COUNT(*) AS customers,
       SUM(c.default_next_month) AS defaults,
	   ROUND(100.0 * AVG(c.default_next_month), 2) AS default_rate_pct
FROM streaks s 
JOIN customers c ON c.customer_id = s.customer_id
GROUP BY s.delay_streak
ORDER BY s.delay_streak;
