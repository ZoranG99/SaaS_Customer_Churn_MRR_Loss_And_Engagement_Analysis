-- 2. How much MRR/ARR has been lost to churn, 
--    and what are the leading churn reasons?

-- 2a. How much MRR/ARR has been lost to churned subscriptions?
SELECT
	plan_tier,
	COUNT(*) churned_subs,
	SUM(mrr_amount) AS total_mrr_lost,
	SUM(arr_amount) AS total_arr_lost
FROM subscriptions
WHERE churn_flag = TRUE
GROUP BY plan_tier
ORDER BY total_arr_lost DESC;

-- 2b. What are the leading churn reasons, by count and % share?
SELECT 
	reason_code,
	COUNT(*) AS churn_count,
	ROUND((COUNT(*)::NUMERIC / SUM(COUNT(*)) OVER () * 100), 1) AS pct_of_churns,
	SUM(refund_amount_usd) AS total_refunded
FROM churn_events
GROUP BY reason_code
ORDER BY churn_count DESC;