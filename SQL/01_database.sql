--=============================
-- Creating the database
--=============================

-- Creating the empty database
CREATE DATABASE ravenstack_churn;

-- Creating the empty tables
CREATE TABLE accounts (
    account_id VARCHAR(10) PRIMARY KEY,
    account_name VARCHAR(100),
    industry VARCHAR(50),
    country VARCHAR(10),
    signup_date DATE,
    referral_source VARCHAR(50),
    plan_tier VARCHAR(20),
    seats INT,
    is_trial BOOLEAN,
    churn_flag BOOLEAN
);

CREATE TABLE subscriptions (
    subscription_id VARCHAR(10) PRIMARY KEY,
    account_id VARCHAR(10) REFERENCES accounts(account_id),
    start_date DATE,
    end_date DATE,
    plan_tier VARCHAR(20),
    seats INT,
    mrr_amount NUMERIC(10, 2),
    arr_amount NUMERIC(10, 2),
    is_trial BOOLEAN,
    upgrade_flag BOOLEAN,
    downgrade_flag BOOLEAN,
    churn_flag BOOLEAN,
    billing_frequency VARCHAR(20),
    auto_renew_flag BOOLEAN
);

CREATE TABLE feature_usage (
    usage_id VARCHAR(10) PRIMARY KEY,
    subscription_id VARCHAR(10) REFERENCES subscriptions(subscription_id),
    usage_date DATE,
    feature_name VARCHAR(50),
    usage_count INT,
    usage_duration_secs INT,
    error_count INT,
    is_beta_feature BOOLEAN
);

CREATE TABLE support_tickets (
    ticket_id VARCHAR(10) PRIMARY KEY,
    account_id VARCHAR(10) REFERENCES accounts(account_id),
    submitted_at TIMESTAMP,
    closed_at TIMESTAMP,
    resolution_time_hours NUMERIC(6, 2),
    priority VARCHAR(20),
    first_response_time_minutes INT,
    satisfaction_score NUMERIC(3, 1),
    escalation_flag BOOLEAN
);

CREATE TABLE churn_events (
    churn_event_id VARCHAR(10) PRIMARY KEY,
    account_id VARCHAR(10) REFERENCES accounts(account_id),
    churn_date DATE,
    reason_code VARCHAR(30),
    refund_amount_usd NUMERIC(10, 2),
    preceding_upgrade_flag BOOLEAN,
    preceding_downgrade_flag BOOLEAN,
    is_reactivation BOOLEAN,
    feedback_text VARCHAR(100)
);