--=============================
-- Exploratory Data Analysis
--=============================

-- 1. What is the churn rate by plan tier, 
--    and how has it trended over time?

-- Does every churned subscription have an end_date?
SELECT 
    churn_flag, 
    COUNT(*) AS total, 
    COUNT(end_date) AS has_end_date
FROM subscriptions
GROUP BY churn_flag;

-- What is the date range we're working with?
SELECT
    MIN(start_date) AS min_start_date,
    MAX(start_date) AS max_start_date,
    MIN(end_date) AS min_end_date, 
    MAX(end_date) AS max_end_date
FROM subscriptions;

-- How many subscriptions churned per plan tier?
SELECT 
    plan_tier, 
    COUNT(*) AS total_subs,
    SUM(CASE WHEN churn_flag THEN 1 ELSE 0 END) AS churned_subs
FROM subscriptions
GROUP BY plan_tier;

-- Does churn cluster at month-end / dataset-end 
-- regardless of plan tier?
SELECT
    DATE_TRUNC('month', end_date)::date AS month_start,
    COUNT(*) AS churn_count
FROM subscriptions
WHERE churn_flag = true
GROUP BY DATE_TRUNC('month', end_date)
ORDER BY month_start;


-- 2. How much MRR/ARR has been lost to churn, 
--    and what are the leading churn reasons?

-- How many subscriptions per account can churn 
-- (1:1 or can an account churn multiple times)?
SELECT
	account_id,
	COUNT(*) AS churned_sub_count
FROM subscriptions
WHERE churn_flag = TRUE 
GROUP BY account_id
ORDER BY churned_sub_count DESC
LIMIT 50;

-- Does every churned subscription have a 
-- matching churn_event, and vice versa?
SELECT 
	(SELECT COUNT(*)
	FROM subscriptions
	WHERE churn_flag = TRUE) AS churned_subs,
	
	(SELECT COUNT(DISTINCT account_id)
	FROM subscriptions
	WHERE churn_flag = TRUE) AS distinct_churned_accounts,
	
	(SELECT COUNT(*)
	FROM churn_events) AS churn_events_rows,
	
	(SELECT COUNT(DISTINCT account_id)
	FROM churn_events) AS distinct_churned_event_accounts;
	
-- What does MRR/ARR look like for churned vs active subscriptions?
SELECT 
	churn_flag,
	COUNT(*),
	ROUND(AVG(mrr_amount), 0) AS avg_mrr,
	ROUND(AVG(arr_amount), 0) AS avg_arr,
	SUM(mrr_amount) AS total_mrr,
	SUM(arr_amount) AS total_arr
FROM subscriptions
GROUP BY churn_flag;


-- 3. Is there a relationship between product usage/engagement 
--    and the likelihood of churn?

-- How many feature_usage rows exist per subscription (any coverage gaps)?
SELECT 
	COUNT(DISTINCT subscription_id) AS subs_with_usage,
	(SELECT COUNT(*) FROM subscriptions) AS total_subs
FROM feature_usage;

-- Date range of usage_date, vs. subscription start/end dates
SELECT
	MIN(usage_date),
	MAX(usage_date)	
FROM feature_usage;

-- Do churned subscriptions have usage records after their end_date? (sanity check)
SELECT COUNT(*)
FROM feature_usage f
JOIN subscriptions s
	ON f.subscription_id = s.subscription_id
WHERE s.churn_flag = TRUE
	AND f.usage_date > s.end_date;
	
-- Quick preview: avg usage_count and error_count 
-- for churned vs active subs (usage only while sub was active)
SELECT
	s.churn_flag,
	COUNT(DISTINCT s.subscription_id) AS sub_count,
	ROUND(AVG(f.usage_count), 2) AS avg_usage_count,
	ROUND(AVG(f.error_count), 2) AS avg_error_count
FROM subscriptions s
LEFT JOIN feature_usage f
	ON f.subscription_id = s.subscription_id
	AND (s.end_date IS NULL OR f.usage_date <= s.end_date)
GROUP BY s.churn_flag;
	
-- Does frequency of use (not per-event count) differ 
-- between churned and active subs?
SELECT
	s.churn_flag,
	COUNT(DISTINCT s.subscription_id) AS sub_count,
	ROUND(AVG(usage_events.event_count), 2) AS avg_usage_events,
	ROUND(AVG(usage_events.distinct_days), 2) AS avg_distinct_days
FROM subscriptions s
LEFT JOIN (
	SELECT
		subscription_id,
		COUNT(*) AS event_count,
		COUNT(DISTINCT usage_date) AS distinct_days
	FROM feature_usage
	GROUP BY subscription_id
	) AS usage_events
	ON usage_events.subscription_id = s.subscription_id
GROUP BY s.churn_flag;






