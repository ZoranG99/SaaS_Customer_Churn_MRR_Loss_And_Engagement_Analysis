--=============================
-- Loading the data
--=============================

-- 1. Loading Accounts table
COPY accounts (account_id, account_name, industry, country, signup_date, referral_source, plan_tier, seats, is_trial, churn_flag)
FROM 'D:/Data_Science/Projects/Portfolio_Projects/SaaS_Customer_Churn_MRR_Loss_And_Engagement_Analysis/Dataset/Raw/accounts.csv' 
DELIMITER ',' CSV HEADER;

-- 2. Loading Subscriptions table
COPY subscriptions (subscription_id, account_id, start_date, end_date, plan_tier,seats, mrr_amount, arr_amount, is_trial, upgrade_flag,
    				downgrade_flag, churn_flag, billing_frequency, auto_renew_flag)
FROM 'D:/Data_Science/Projects/Portfolio_Projects/SaaS_Customer_Churn_MRR_Loss_And_Engagement_Analysis/Dataset/Raw/subscriptions.csv' 
DELIMITER ',' CSV HEADER;


-- 3. Loading Feature_usage table
-- Note: raw CSV has 21 duplicate usage_id values, which blocks the PK on direct load.

-- Droping the PK constraint
ALTER TABLE feature_usage DROP CONSTRAINT feature_usage_pkey;

-- Loading the table
COPY feature_usage (usage_id, subscription_id, usage_date, feature_name, usage_count, usage_duration_secs, error_count, is_beta_feature)
FROM 'D:/Data_Science/Projects/Portfolio_Projects/SaaS_Customer_Churn_MRR_Loss_And_Engagement_Analysis/Dataset/Raw/feature_usage.csv' 
DELIMITER ',' CSV HEADER;

-- How many usage_ids are duplicated, and how many times does each one repeat?
SELECT 
	usage_id, 
	COUNT(*) AS occurrences
FROM feature_usage
GROUP BY usage_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

-- What do the actual duplicate rows look like side by side, for comparison?
SELECT *
FROM feature_usage
WHERE usage_id IN (
    SELECT usage_id
    FROM feature_usage
    GROUP BY usage_id
    HAVING COUNT(*) > 1
)
ORDER BY usage_id;

-- Adding a new auto-incrementing surrogate key
ALTER TABLE feature_usage ADD COLUMN usage_pk SERIAL PRIMARY KEY;

-- Quick verification
SELECT 
	COUNT(*), 
	COUNT(DISTINCT usage_pk) 
FROM feature_usage;


-- 4. Loading Support_tickets table
COPY support_tickets (ticket_id, account_id, submitted_at, closed_at, resolution_time_hours, priority, first_response_time_minutes,
    				  satisfaction_score, escalation_flag)
FROM 'D:/Data_Science/Projects/Portfolio_Projects/SaaS_Customer_Churn_MRR_Loss_And_Engagement_Analysis/Dataset/Raw/support_tickets.csv' 
DELIMITER ',' CSV HEADER;

-- 5. Loading Churn_events table
COPY churn_events (churn_event_id, account_id, churn_date, reason_code, refund_amount_usd, preceding_upgrade_flag, preceding_downgrade_flag,
				   is_reactivation, feedback_text)
FROM 'D:/Data_Science/Projects/Portfolio_Projects/SaaS_Customer_Churn_MRR_Loss_And_Engagement_Analysis/Dataset/Raw/churn_events.csv' 
DELIMITER ',' CSV HEADER;


--=============================
-- Post-Load Validation Checks
--=============================

-- Columns count check
SELECT
    table_name,
    (SELECT COUNT(*) 
     FROM information_schema.columns
     WHERE columns.table_name = tables.table_name
     ) AS column_count
FROM information_schema.tables AS tables
WHERE table_schema = 'public'
ORDER BY table_name;

-- Row counts check
SELECT 'accounts' AS table_name, COUNT(*) AS row_count FROM accounts
UNION ALL
SELECT 'subscriptions', COUNT(*) FROM subscriptions
UNION ALL
SELECT 'feature_usage', COUNT(*) FROM feature_usage
UNION ALL
SELECT 'support_tickets', COUNT(*) FROM support_tickets
UNION ALL
SELECT 'churn_events', COUNT(*) FROM churn_events
ORDER BY table_name;

-- Listing all foreign key constraints and what they reference
SELECT
    ccu.table_name AS parent_table,
    ccu.column_name AS parent_column,
    tc.table_name AS child_table,
    kcu.column_name AS child_column
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage ccu
    ON tc.constraint_name = ccu.constraint_name
WHERE tc.constraint_type = 'FOREIGN KEY'
ORDER BY child_table;

-- Orphan Row Check (Foreign Key Integrity)
SELECT * 
FROM subscriptions s
LEFT JOIN accounts a 
	ON s.account_id = a.account_id
WHERE a.account_id IS NULL;

SELECT * 
FROM feature_usage f
LEFT JOIN subscriptions s 
	ON f.subscription_id = s.subscription_id
WHERE s.subscription_id IS NULL;

SELECT * 
FROM support_tickets t
LEFT JOIN accounts a 
	ON t.account_id = a.account_id
WHERE a.account_id IS NULL;

SELECT * 
FROM churn_events c
LEFT JOIN accounts a 
	ON c.account_id = a.account_id
WHERE a.account_id IS NULL;


