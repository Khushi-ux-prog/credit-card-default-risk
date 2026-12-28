
-- q06: top 100 high-exposure customers ranked by delinquency severity
-- NTILE(10) splits customers into exposure deciles; RANK() orders by severity, then exposure

 -- rolling: running total of overdue months up to each month, plus that month's bill
WITH rolling AS (
    SELECT r.customer_id, r.month_index, b.bill_amt,
           SUM(r.delay_months) OVER (PARTITION BY r.customer_id ORDER BY r.month_index DESC
		                             ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cum_delay
	FROM repayment_status r
    JOIN billing_history b ON b.customer_id = r.customer_id AND b.month_index = r.month_index
 -- latest: September only, so severity_6m is the 6-month total and exposure is the September bill
), latest AS (
     SELECT customer_id, cum_delay AS severity_6m, bill_amt AS exposure_ntd	
	 FROM rolling
	 WHERE month_index = 1
 -- scored: split customers into 10 equal exposure groups (decile 1 = biggest bills)
), scored AS (
     SELECT *, NTILE(10) OVER (ORDER BY exposure_ntd DESC) AS exposure_decile
	 FROM latest
)
 -- final SELECT: keep the top 2 deciles, rank by severity then exposure, keep the top 100
SELECT customer_id, exposure_ntd, severity_6m, exposure_decile,
      RANK() OVER (ORDER BY severity_6m DESC, exposure_ntd DESC) AS risk_rank
FROM scored
WHERE exposure_decile <= 2
ORDER BY risk_rank
LIMIT 100;	  
		     
	   

	   