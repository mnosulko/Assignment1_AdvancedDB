CREATE DATABASE banking_fraud_system;

CREATE TABLE customers (
    customer_id BIGSERIAL PRIMARY KEY,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(255) UNIQUE,
    birth_date DATE,
    country_code VARCHAR(10),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE accounts (
    account_id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT REFERENCES customers(customer_id),
    account_number VARCHAR(50) UNIQUE,
    currency VARCHAR(10),
    balance DECIMAL(15,2) DEFAULT 0 CHECK (balance >= 0),
    status VARCHAR(20),
    opened_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE cards (
    card_id BIGSERIAL PRIMARY KEY,
    account_id BIGINT REFERENCES accounts(account_id),
    card_number_hash VARCHAR(255) UNIQUE,
    card_type VARCHAR(50),
    status VARCHAR(20),
    expiration_date DATE
);

CREATE TABLE transactions (
    transaction_id BIGSERIAL PRIMARY KEY,
    account_id BIGINT REFERENCES accounts(account_id),
    card_id BIGINT REFERENCES cards(card_id),
    amount DECIMAL(15,2) CHECK (amount > 0),
    currency VARCHAR(10),
    merchant_category VARCHAR(100),
    merchant_country VARCHAR(10),
    status VARCHAR(20),
    risk_score INT DEFAULT 0,
    transaction_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE transaction_status_history (
    history_id BIGSERIAL PRIMARY KEY,
    transaction_id BIGINT REFERENCES transactions(transaction_id),
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    changed_by VARCHAR(100)
);

CREATE TABLE fraud_rules (
    rule_id BIGSERIAL PRIMARY KEY,
    rule_name VARCHAR(100),
    rule_type VARCHAR(50),
    threshold_value INT,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE fraud_alerts (
    alert_id BIGSERIAL PRIMARY KEY,
    transaction_id BIGINT REFERENCES transactions(transaction_id),
    rule_id BIGINT REFERENCES fraud_rules(rule_id),
    reason TEXT,
    risk_score INT,
    alert_status VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE audit_log (
    audit_id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT REFERENCES customers(customer_id),
    table_name VARCHAR(100),
    operation VARCHAR(20),
    old_value JSONB,
    new_value JSONB,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE accounts
ADD CONSTRAINT chk_account_currency
CHECK (currency IN ('UAH', 'USD', 'EUR'));

ALTER TABLE transactions
ADD CONSTRAINT chk_transaction_currency
CHECK (currency IN ('UAH', 'USD', 'EUR'));

ALTER TABLE transactions
ADD CONSTRAINT chk_transaction_status
CHECK (
    status IN (
        'PENDING',
        'APPROVED',
        'DECLINED',
        'FLAGGED'
    )
);

ALTER TABLE accounts
ADD CONSTRAINT chk_account_status
CHECK (
    status IN (
        'ACTIVE',
        'BLOCKED',
        'CLOSED'
    )
);

ALTER TABLE cards
ADD CONSTRAINT chk_card_status
CHECK (
    status IN (
        'ACTIVE',
        'BLOCKED',
        'EXPIRED'
    )
);

ALTER TABLE fraud_alerts
ADD CONSTRAINT chk_alert_status
CHECK (
    alert_status IN (
        'OPEN',
        'UNDER_REVIEW',
        'RESOLVED'
    )
);

INSERT INTO customers (
    first_name,
    last_name,
    email,
    birth_date,
    country_code
)
VALUES
('Anna', 'Shevchenko', 'anna1@gmail.com', '2000-05-10', 'UA'),
('Ivan', 'Petrenko', 'ivan2@gmail.com', '1998-11-21', 'UA'),
('John', 'Smith', 'john3@gmail.com', '1995-07-15', 'US'),
('Maria', 'Johnson', 'maria4@gmail.com', '1999-02-03', 'GB'),
('Oleksii', 'Bondarenko', 'oleksii5@gmail.com', '2001-09-14', 'UA'),
('Sophia', 'Brown', 'sophia6@gmail.com', '1997-12-01', 'CA'),
('Maksym', 'Tkachenko', 'maksym7@gmail.com', '2002-06-18', 'UA'),
('Daniel', 'Wilson', 'daniel8@gmail.com', '1994-03-27', 'US');

INSERT INTO accounts (
    customer_id,
    account_number,
    currency,
    balance,
    status
)
VALUES
(1, 'UA123456789', 'UAH', 10000, 'ACTIVE'),
(2, 'UA987654321', 'USD', 5000, 'ACTIVE'),
(3, 'US555666777', 'EUR', 8000, 'BLOCKED'),
(4, 'GB111222333', 'USD', 15000, 'ACTIVE'),
(5, 'UA444555666', 'UAH', 3000, 'ACTIVE'),
(6, 'CA777888999', 'EUR', 9200, 'ACTIVE'),
(7, 'UA999888777', 'UAH', 1200, 'BLOCKED'),
(8, 'US111333555', 'USD', 40000, 'ACTIVE');

INSERT INTO cards (
    account_id,
    card_number_hash,
    card_type,
    status,
    expiration_date
)
VALUES
(1, 'hash_card_1111', 'VISA', 'ACTIVE', '2028-12-31'),
(2, 'hash_card_2222', 'MasterCard', 'ACTIVE', '2027-08-31'),
(3, 'hash_card_3333', 'VISA', 'BLOCKED', '2026-05-31'),
(4, 'hash_card_4444', 'MasterCard', 'ACTIVE', '2029-01-31'),
(5, 'hash_card_5555', 'VISA', 'ACTIVE', '2028-07-15'),
(6, 'hash_card_6666', 'MasterCard', 'ACTIVE', '2027-10-20'),
(7, 'hash_card_7777', 'VISA', 'EXPIRED', '2025-04-01'),
(8, 'hash_card_8888', 'MasterCard', 'ACTIVE', '2030-11-11');

INSERT INTO fraud_rules (
    rule_name,
    rule_type,
    threshold_value,
    is_active
)
VALUES
('High Amount Transaction', 'AMOUNT', 50000, TRUE),
('High Risk Country', 'COUNTRY', 1, TRUE),
('Too Many Transactions', 'VELOCITY', 20, TRUE),
('Night Transaction', 'TIME', 1, TRUE),
('Multiple Countries', 'LOCATION', 3, TRUE);

INSERT INTO transactions (
    account_id,
    card_id,
    amount,
    currency,
    merchant_category,
    merchant_country,
    status
)
VALUES
(1, 1, 1200, 'UAH', 'FOOD', 'UA', 'APPROVED'),
(2, 2, 70000, 'USD', 'CRYPTO', 'RU', 'PENDING'),
(1, 1, 3500, 'UAH', 'TECH', 'US', 'APPROVED'),
(4, 4, 25000, 'USD', 'TRAVEL', 'GB', 'APPROVED'),
(5, 5, 500, 'UAH', 'FOOD', 'UA', 'APPROVED'),
(6, 6, 150000, 'EUR', 'CRYPTO', 'IR', 'FLAGGED'),
(8, 8, 7500, 'USD', 'SHOPPING', 'US', 'APPROVED'),
(2, 2, 45000, 'USD', 'GAMBLING', 'RU', 'PENDING'),
(4, 4, 900, 'USD', 'SUBSCRIPTION', 'DE', 'APPROVED'),
(5, 5, 62000, 'UAH', 'TECH', 'KP', 'FLAGGED');

CREATE OR REPLACE FUNCTION is_high_risk_country(country TEXT)
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN country IN ('RU', 'KP', 'IR');
END;
$$;

CREATE OR REPLACE FUNCTION calculate_transaction_risk_score(
    p_transaction_id BIGINT
)
RETURNS INT
LANGUAGE plpgsql
AS $$
DECLARE
    total_score INT := 0;
    trans RECORD;
BEGIN

    SELECT *
    INTO trans
    FROM transactions
    WHERE transaction_id = p_transaction_id;

    IF trans.amount > 50000 THEN
        total_score := total_score + 50;
    END IF;

    IF is_high_risk_country(trans.merchant_country) THEN
        total_score := total_score + 30;
    END IF;

    IF trans.merchant_category = 'GAMBLING' THEN
        total_score := total_score + 20;
    END IF;

    IF trans.merchant_category = 'CRYPTO' THEN
        total_score := total_score + 25;
    END IF;

    RETURN total_score;

END;
$$;

CREATE OR REPLACE PROCEDURE create_fraud_alert(
    p_transaction_id BIGINT,
    p_reason TEXT,
    p_risk_score INT
)
LANGUAGE plpgsql
AS $$
BEGIN

    INSERT INTO fraud_alerts (
        transaction_id,
        reason,
        risk_score,
        alert_status
    )
    VALUES (
        p_transaction_id,
        p_reason,
        p_risk_score,
        'OPEN'
    );

END;
$$;

CREATE OR REPLACE FUNCTION evaluate_transaction_risk()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    calculated_score INT;
BEGIN

    calculated_score :=
        calculate_transaction_risk_score(NEW.transaction_id);

    UPDATE transactions
    SET risk_score = calculated_score
    WHERE transaction_id = NEW.transaction_id;

    IF calculated_score >= 70 THEN

        UPDATE transactions
        SET status = 'FLAGGED'
        WHERE transaction_id = NEW.transaction_id;

        CALL create_fraud_alert(
            NEW.transaction_id,
            'High risk transaction',
            calculated_score
        );

    END IF;

    RETURN NEW;

END;
$$;

CREATE OR REPLACE FUNCTION track_transaction_status()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN

    IF OLD.status IS DISTINCT FROM NEW.status THEN

        INSERT INTO transaction_status_history (
            transaction_id,
            old_status,
            new_status,
            changed_by
        )
        VALUES (
            NEW.transaction_id,
            OLD.status,
            NEW.status,
            CURRENT_USER
        );

    END IF;

    RETURN NEW;

END;
$$;

CREATE OR REPLACE FUNCTION audit_customer_changes()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN

    INSERT INTO audit_log (
        customer_id,
        table_name,
        operation,
        old_value,
        new_value
    )
    VALUES (
        COALESCE(NEW.customer_id, OLD.customer_id),
        TG_TABLE_NAME,
        TG_OP,
        to_jsonb(OLD),
        to_jsonb(NEW)
    );

    RETURN NEW;

END;
$$;

CREATE TRIGGER trg_evaluate_transaction
AFTER INSERT ON transactions
FOR EACH ROW
EXECUTE FUNCTION evaluate_transaction_risk();

CREATE TRIGGER trg_transaction_status
AFTER UPDATE ON transactions
FOR EACH ROW
EXECUTE FUNCTION track_transaction_status();

CREATE TRIGGER trg_audit_customers
AFTER INSERT OR UPDATE OR DELETE
ON customers
FOR EACH ROW
EXECUTE FUNCTION audit_customer_changes();

CREATE VIEW vw_recent_transactions AS
SELECT
    transaction_id,
    account_id,
    amount,
    currency,
    merchant_category,
    merchant_country,
    status,
    risk_score,
    transaction_at
FROM transactions
WHERE transaction_at >= CURRENT_DATE - INTERVAL '7 days';

CREATE VIEW vw_flagged_transactions AS
SELECT
    transaction_id,
    account_id,
    amount,
    currency,
    merchant_country,
    risk_score,
    status
FROM transactions
WHERE status = 'FLAGGED';

CREATE VIEW vw_customer_accounts AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    a.account_id,
    a.account_number,
    a.balance,
    a.currency,
    a.status
FROM customers c
JOIN accounts a
ON c.customer_id = a.customer_id;

CREATE MATERIALIZED VIEW mv_daily_fraud_summary AS
SELECT
    DATE(transaction_at) AS transaction_date,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_transaction_amount,
    COUNT(*) FILTER (
        WHERE status = 'FLAGGED'
    ) AS flagged_transactions,
    SUM(amount) FILTER (
        WHERE status = 'FLAGGED'
    ) AS suspicious_transaction_amount,
    AVG(risk_score) AS average_risk_score
FROM transactions
GROUP BY DATE(transaction_at);

SELECT *
FROM transactions
WHERE risk_score >= 70;

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    AVG(t.risk_score) AS avg_risk
FROM customers c
JOIN accounts a
    ON c.customer_id = a.customer_id
JOIN transactions t
    ON a.account_id = t.account_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY avg_risk DESC;

SELECT
    alert_status,
    COUNT(*) AS total_alerts
FROM fraud_alerts
GROUP BY alert_status;

SELECT
    merchant_country,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount
FROM transactions
GROUP BY merchant_country
ORDER BY total_amount DESC;

SELECT *
FROM vw_flagged_transactions;

REFRESH MATERIALIZED VIEW mv_daily_fraud_summary;