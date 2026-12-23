--q02: default rate by education, marriage and age group
--The CTE turns number codes into readable labels; UNION ALL stacks the three results 

WITH labelled AS (
     SELECT default_next_month,
	        CASE education WHEN 1 THEN 'Graduate school'
			               WHEN 2 THEN 'University'
						   WHEN 3 THEN 'High school'
						   ELSE 'Others' END AS education_label,
			CASE marriage WHEN 1 THEN 'Married'
			              WHEN 2 THEN 'Single'
						  ELSE 'Others' END AS marriage_label,
			age_group
     FROM customers
)
SELECT 'education' AS segment_type, education_label AS segment,
       COUNT(*) AS customers, SUM(default_next_month) AS defaults,
	   ROUND(100.0 * AVG(default_next_month),2) AS default_rate_pct
FROM labelled
GROUP BY education_label
UNION ALL
SELECT 'marriage', marriage_label,
COUNT(*), SUM(default_next_month), ROUND(100.0 * AVG(default_next_month),2)
FROM labelled
GROUP BY marriage_label
UNION ALL 
SELECT 'age_group', age_group, COUNT(*), SUM(default_next_month), ROUND(100.0 * AVG(default_next_month),2)
FROM labelled
GROUP BY age_group
ORDER BY segment_type, segment;
   
	   

			