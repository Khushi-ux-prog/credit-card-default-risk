# HDFC Credit Card Default Risk

Predicting next-month credit card default for 30,000 customers and showing which customer segments carry the most risk (Python, SQL, Power BI).

## Data source

- Source: UCI Machine Learning Repository, Default of Credit Card Clients (ID 350)
- Downloaded on: 9 December 2026
- File: default of credit card clients.xls
- MD5 of the file: 5e02c84e232742c01393bd89e2fae203
- Checks: 30,000 rows x 25 columns, 6,636 defaulters (22.12%), total LIMIT_BAL 5,024,529,680
- All amounts are in New Taiwan Dollars (NT$)

## Evidence

### Week 1
- Data load check: ![load check](docs/evidence/w1_load_check.png)

- Category code fixes: ![code fixes](docs/evidence/w1_code_fixes.png)

- Feature summary: ![features](docs/evidence/w1_features.png)

- EDA highlights: ![eda](docs/evidence/w1_eda.png)

### Week 2
- Row-count reconciliation: ![row counts](docs/evidence/w2_rowcounts.png)
- Database design (ERD): ![erd](docs/erd.png)
- Tier default rates: ![tier rates](docs/evidence/w2_tier_rates.png)
- Delinquency ranking: ![delinquency rank](docs/evidence/w2_delinquency_rank.png)

## Tools & References
- Claude (Anthropic) was used for guidance, explanations and code review. I ran and checked all code and can explain it.
- UCI Machine Learning Repository: Default of Credit Card Clients (Yeh & Lien, 2009)
