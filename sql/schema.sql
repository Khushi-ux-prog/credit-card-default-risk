-- schema.sql: the tables of the credit risk database (SQLite)
-- Month numbering: month_index 1 = September 2005 (latest) ... 6 = April 2005 (oldest)

PRAGMA foreign_keys = ON;   -- make SQLite enforce the links between tables

-- One row per customer
CREATE TABLE customers (
    customer_id        INTEGER PRIMARY KEY,
    limit_bal          INTEGER NOT NULL CHECK (limit_bal > 0),
    sex                INTEGER NOT NULL CHECK (sex IN (1, 2)),
    education          INTEGER NOT NULL CHECK (education BETWEEN 1 AND 4),
    marriage           INTEGER NOT NULL CHECK (marriage BETWEEN 1 AND 3),
    age                INTEGER NOT NULL CHECK (age >= 18),
    age_group          TEXT    NOT NULL,
    default_next_month INTEGER NOT NULL CHECK (default_next_month IN (0, 1))
);

-- One row per customer per month: the bill and the payment
CREATE TABLE billing_history (
    customer_id     INTEGER NOT NULL,
    month_index     INTEGER NOT NULL CHECK (month_index BETWEEN 1 AND 6),
    statement_month TEXT    NOT NULL,
    bill_amt        INTEGER NOT NULL,                      -- can be negative (credit balance)
    pay_amt         INTEGER NOT NULL CHECK (pay_amt >= 0),
    PRIMARY KEY (customer_id, month_index),
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

-- One row per customer per month: repayment status and months overdue
CREATE TABLE repayment_status (
    customer_id  INTEGER NOT NULL,
    month_index  INTEGER NOT NULL CHECK (month_index BETWEEN 1 AND 6),
    pay_status   INTEGER NOT NULL CHECK (pay_status BETWEEN -2 AND 9),
    delay_months INTEGER NOT NULL CHECK (delay_months >= 0),
    PRIMARY KEY (customer_id, month_index),
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

-- One row per customer: features built in Python
CREATE TABLE customer_features (
    customer_id       INTEGER PRIMARY KEY,
    util_avg_6m       REAL,
    util_max_6m       REAL,
    util_trend        REAL,
    pay_ratio_1       REAL,
    pay_ratio_2       REAL,
    pay_ratio_3       REAL,
    pay_ratio_4       REAL,
    pay_ratio_5       REAL,
    months_delayed_6m INTEGER,
    max_delay_6m      INTEGER,
    recent_delay      INTEGER,
    delay_streak      INTEGER,
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

-- One row per customer: model results (filled in Week 3)
CREATE TABLE model_scores (
    customer_id   INTEGER PRIMARY KEY,
    pd_score      REAL CHECK (pd_score BETWEEN 0 AND 1),   -- probability of default
    risk_band     TEXT,
    flagged       INTEGER CHECK (flagged IN (0, 1)),
    model_version TEXT,
    scored_at     TEXT,
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

-- Indexes make look-ups by customer and by month faster
CREATE INDEX idx_billing_month ON billing_history (month_index);
CREATE INDEX idx_repayment_month ON repayment_status (month_index);
