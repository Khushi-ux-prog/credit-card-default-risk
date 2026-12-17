# Cleaning Log v1

| ID | What I checked or changed | Finding | Decision |
|----|---------------------------|---------|----------|
| C-01 | Column names | Mixed upper/lower case; PAY_0 has no PAY_1 | Lower-cased all names; renamed PAY_0 to pay_1 and target to default_next_month |
| C-02 | EDUCATION | Codes 0, 5, 6 are not documented (14, 280 and 51 rows) | Mapped to 4 (Others); group 4 now has 468 rows |
| C-03 | MARRIAGE | Code 0 is not documented (54 rows) | Mapped to 3 (Others); group 3 now has 377 rows |
| C-04 | PAY codes -2 and 0 | -2: tiny bills, a third zero or negative, default rate 13.2% (no card use). 0: large bills, small payments, default rate 12.8% (revolving balance, not late) | Kept the raw values; created pay_1_delay to pay_6_delay plus no_use (-2) and paid_full (-1) flags for each month |
| C-05 | Duplicates | No duplicate IDs. 35 groups (70 rows) are identical except for ID; about 86% have zero bills in all six months (inactive accounts) | Kept all rows because different customers can have identical profiles |
| C-06 | Outliers | limit_bal up to NT$1,000,000; bill_amt1 from -165,580 to 964,511; pay_amt1 up to 873,552; 1,930 customers have a negative bill | No rows deleted. Negative bills kept as valid credit balances. Capping at the 1st and 99th percentile only for the linear model, inside the Week 3 pipeline |
| C-07 | Utilization | Bill divided by credit limit; a few values are very large | Capped at 3.0; created util_1 to util_6, util_avg_6m, util_max_6m and util_trend |
| C-08 | Payment-to-bill ratio | Payment divided by the previous month's bill; when that bill is zero or negative there is nothing to pay | Set the ratio to 1.0 with a no_bill flag; capped at 5.0; created pay_ratio_1 to pay_ratio_5 and no_bill_1 to no_bill_5 |
| C-09 | Delinquency features | Customers differ in how often, how badly and how recently they paid late | Created months_delayed_6m, max_delay_6m, recent_delay and delay_streak from the pay_x_delay columns |
| C-10 | Age groups | Ages run from 21 to 79 | Grouped into 21-25, 26-35, 36-45, 46-55 and 56+ (age_group); sex is kept only for fairness checks, not as a model input |