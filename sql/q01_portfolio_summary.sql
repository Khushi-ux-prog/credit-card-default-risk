-- q01: portfolio summary
-- Counts customers and defaulters, the default rate, the total credit limit,
-- and the total exposure (money owed on the September bill; negative bills count as 0)

SELECT COUNT(*) AS customers,
       SUM(c.default_next_month) AS defaulters,
       ROUND(100.0 * AVG(c.default_next_month), 2) AS default_rate_pct,
       SUM(c.limit_bal) AS total_limit_ntd,
       SUM(CASE WHEN b.bill_amt > 0 THEN b.bill_amt ELSE 0 END) AS total_exposure_ntd
FROM customers c
JOIN billing_history b ON b.customer_id = c.customer_id
WHERE b.month_index = 1;