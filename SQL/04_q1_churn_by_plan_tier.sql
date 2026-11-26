-- 1. What is the churn rate by plan tier, 
--    and how has it trended over time?

WITH months AS (
    SELECT generate_series(
        DATE_TRUNC('month', (SELECT MIN(start_date) FROM subscriptions)),
        DATE_TRUNC('month', (SELECT MAX(start_date) FROM subscriptions)),
        INTERVAL '1 month'
    )::date AS month_start
),
plan_tiers AS (
    SELECT DISTINCT plan_tier 
    FROM subscriptions
),
grid AS (
    SELECT 
    	m.month_start, 
    	p.plan_tier
    FROM months m
    CROSS JOIN plan_tiers p
),
active_counts AS (
    SELECT
        g.month_start,
        g.plan_tier,
        COUNT(s.subscription_id) AS active_subs
    FROM grid g
    LEFT JOIN subscriptions s
        ON s.plan_tier = g.plan_tier
        AND s.start_date < g.month_start
        AND (s.end_date >= g.month_start OR s.end_date IS NULL)
    GROUP BY 
    	g.month_start, 
    	g.plan_tier
),
churned_counts AS (
    SELECT
        DATE_TRUNC('month', end_date)::date AS month_start,
        plan_tier,
        COUNT(*) AS churned_subs
    FROM subscriptions
    WHERE churn_flag = true
    GROUP BY 
    	DATE_TRUNC('month', end_date), 
    	plan_tier
)
SELECT
    a.month_start,
    a.plan_tier,
    a.active_subs,
    COALESCE(c.churned_subs, 0) AS churned_subs,
    ROUND(
        COALESCE(c.churned_subs, 0)::numeric / NULLIF(a.active_subs, 0) * 100,
        2
    ) AS churn_rate_pct
FROM active_counts a
LEFT JOIN churned_counts c
    ON a.month_start = c.month_start 
    AND a.plan_tier = c.plan_tier
ORDER BY 
	a.plan_tier, 
	a.month_start;

