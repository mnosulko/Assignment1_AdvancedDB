# Banking Fraud Monitoring System

## Project Overview

This project is a banking fraud monitoring system created in PostgreSQL.
The system stores customers, accounts, cards and transactions.

It also detects suspicious transactions automatically using triggers and fraud rules.

The project includes:

* tables
* constraints
* functions
* procedures
* triggers
* views
* materialized views

---

## Setup Instructions

1. Create PostgreSQL database:

CREATE DATABASE banking_fraud_system;

2. Open the SQL file.

3. Run the script step by step or all at once.

4. After running the script, the database will contain:

* tables
* test data
* functions
* triggers
* views
* materialized views

---

## Assumptions

* One customer can have multiple accounts.
* One account can have multiple cards.
* Transactions with high amount or risky country are considered suspicious.
* Only UAH, USD and EUR currencies are allowed.
* Fraud alerts are created automatically for risky transactions.

---

## Fraud Logic

The system calculates transaction risk score automatically.

Risk score increases when:

* transaction amount is higher than 50000
* merchant country is risky
* merchant category is CRYPTO or GAMBLING

If risk score is too high:

* transaction status becomes FLAGGED
* fraud alert is created automatically

Triggers are also used for:

* transaction status history
* audit logging

---

## Materialized View Refresh Strategy

The project uses a materialized view:
`mv_daily_fraud_summary`

It stores daily fraud analytics and statistics.

To refresh the data manually:

REFRESH MATERIALIZED VIEW mv_daily_fraud_summary;

The refresh can also be automated using pg_cron or external schedulers.
