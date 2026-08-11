CREATE DATABASE IF NOT EXISTS loan_collections;
USE loan_collections;

DROP TABLE IF EXISTS collection_attempts;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS emi_schedule;
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS agents;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id VARCHAR(10) PRIMARY KEY,
    age INT NOT NULL,
    city VARCHAR(50),
    region VARCHAR(20),
    monthly_income DECIMAL(12,2),
    risk_category VARCHAR(10)
);

CREATE TABLE agents (
    agent_id VARCHAR(10) PRIMARY KEY,
    agent_name VARCHAR(50),
    region VARCHAR(20),
    experience_level VARCHAR(20)
);

CREATE TABLE loans (
    loan_id VARCHAR(12) PRIMARY KEY,
    customer_id VARCHAR(10),
    loan_date DATE,
    loan_amount DECIMAL(14,2),
    interest_rate DECIMAL(5,2),
    tenure_months INT,
    risk_category VARCHAR(10),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE emi_schedule (
    emi_id VARCHAR(12) PRIMARY KEY,
    loan_id VARCHAR(12),
    due_date DATE,
    emi_amount DECIMAL(14,2),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);

CREATE TABLE payments (
    payment_id VARCHAR(14) PRIMARY KEY,
    emi_id VARCHAR(12),
    loan_id VARCHAR(12),
    payment_date DATE,
    amount_paid DECIMAL(14,2),
    payment_method VARCHAR(30),
    FOREIGN KEY (emi_id) REFERENCES emi_schedule(emi_id),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);

CREATE TABLE collection_attempts (
    attempt_id VARCHAR(14) PRIMARY KEY,
    loan_id VARCHAR(12),
    emi_id VARCHAR(12),
    agent_id VARCHAR(10),
    attempt_date DATE,
    outcome VARCHAR(30),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    FOREIGN KEY (emi_id) REFERENCES emi_schedule(emi_id),
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id)
);

CREATE INDEX idx_loans_customer ON loans(customer_id);
CREATE INDEX idx_emi_loan ON emi_schedule(loan_id);
CREATE INDEX idx_payments_loan ON payments(loan_id);
CREATE INDEX idx_attempts_agent ON collection_attempts(agent_id);
CREATE INDEX idx_attempts_date ON collection_attempts(attempt_date);