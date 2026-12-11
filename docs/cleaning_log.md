# Cleaning Log v1

| ID | What I checked or changed | Finding | Decision |
|----|---------------------------|---------|----------|
| C-01 | Column names | Mixed upper/lower case; PAY_0 has no PAY_1 | Lower-cased all names; renamed PAY_0 to pay_1 and target to default_next_month |
| C-02 | EDUCATION | Codes 0, 5, 6 are not documented (14, 280 and 51 rows) | Mapped to 4 (Others); group 4 now has 468 rows |
| C-03 | MARRIAGE | Code 0 is not documented (54 rows) | Mapped to 3 (Others); group 3 now has 377 rows |
| C-04 | PAY codes -2 and 0 | -2: tiny bills, a third zero or negative, default rate 13.2% (no card use). 0: large bills (about 64% of limit), small payments, default rate 12.8% (revolving balance, not late) | Kept the raw values; later create pay_x_delay = max(pay_x, 0) plus flags for -2 and -1 |