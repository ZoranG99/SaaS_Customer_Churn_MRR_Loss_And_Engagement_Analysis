-- 3. Is there a relationship between product usage/engagement 
--    and the likelihood of churn?

SELECT
    s.subscription_id,
    s.churn_flag,
    ROUND(AVG(f.usage_count), 2) AS avg_usage_count,
    ROUND(AVG(f.error_count), 2) AS avg_error_count,
    COUNT(f.usage_id) AS total_usage_events
FROM subscriptions s
LEFT JOIN feature_usage f
    ON f.subscription_id = s.subscription_id
    AND (s.end_date IS NULL OR f.usage_date <= s.end_date)
GROUP BY 
	s.subscription_id, 
	s.churn_flag
HAVING COUNT(f.usage_id) > 0
ORDER BY s.subscription_id;