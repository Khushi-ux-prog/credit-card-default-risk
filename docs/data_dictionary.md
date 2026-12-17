# Data Dictionary

Source: UCI Default of Credit Card Clients (ID 350), 30,000 customers, April to September 2005. All amounts are in New Taiwan Dollars (NT$). Month numbering: 1 = September 2005 (latest) to 6 = April 2005 (oldest).

## Original columns
| Column | Description |
|---|---|
| id | Customer ID (unique) |
| limit_bal | Credit limit (NT$) |
| sex | 1 = male, 2 = female. Used only for fairness checks, never as a model input |
| education | 1 graduate school, 2 university, 3 high school, 4 others (codes 0, 5, 6 regrouped into 4) |
| marriage | 1 married, 2 single, 3 others (code 0 regrouped into 3) |
| age | Age in years |
| pay_1 to pay_6 | Repayment status: -2 no card use, -1 paid in full, 0 revolving balance (not late), 1 to 9 months late. pay_1 was called PAY_0 in the original file |
| bill_amt1 to bill_amt6 | Monthly bill (NT$); can be negative (credit balance) |
| pay_amt1 to pay_amt6 | Amount paid that month (NT$) |
| default_next_month | Target: 1 = defaulted in October 2005, 0 = did not |

## Engineered columns
| Column | Rule | Description |
|---|---|---|
| pay_1_delay to pay_6_delay | C-04 | Months overdue, never below 0 |
| pay_1_no_use to pay_6_no_use | C-04 | 1 if the status was -2 |
| pay_1_paid_full to pay_6_paid_full | C-04 | 1 if the status was -1 |
| util_1 to util_6 | C-07 | Bill divided by credit limit, capped at 3.0 |
| util_avg_6m, util_max_6m, util_trend | C-07 | Average, highest, and latest-minus-oldest utilization |
| pay_ratio_1 to pay_ratio_5 | C-08 | Payment divided by the previous month's bill, capped at 5.0; 1.0 if there was no bill |
| no_bill_1 to no_bill_5 | C-08 | 1 if the previous month's bill was zero or negative |
| months_delayed_6m | C-09 | Number of the 6 months paid late |
| max_delay_6m | C-09 | Longest delay in the 6 months |
| recent_delay | C-09 | 1 if late in September |
| delay_streak | C-09 | Late months in a row, counting back from September |
| age_group | C-10 | 21-25, 26-35, 36-45, 46-55, 56+ |

## Assumptions
- The payment made in a month is treated as paying the previous month's bill (pay_amt1 in September against bill_amt2 in August).
- Codes -2 and 0 are kept as they are; see the cleaning log (C-04).
- Credit limit tiers (used in the EDA): Low up to 50,000, Medium up to 140,000, High up to 240,000, Premium above 240,000 (PRD cut-offs, which match the portfolio quartiles).