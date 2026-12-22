CREATE DATABASE telcochurndb;

USE telcochurndb;
GO

-- Quick check on row count and nulls after importing telco_clean.csv
SELECT TOP 5 * FROM telco_churn;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(CASE WHEN contract IS NULL OR monthly_charges IS NULL OR churn_value IS NULL THEN 1 ELSE 0 END) AS null_checks
FROM telco_churn;


-- Overall churn KPIs, revenue lost, and CLTV comparison
SELECT
    COUNT(*) AS total_customers,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS churn_rate_pct,
    ROUND(SUM(monthly_charges), 2) AS total_monthly_revenue,
    ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END), 2) AS monthly_revenue_lost,
    CAST(ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END) * 100.0 / SUM(monthly_charges), 2) AS DECIMAL(5,2)) AS revenue_churn_pct,
    ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END) * 12, 2) AS annualized_revenue_lost,
    ROUND(AVG(CASE WHEN churn_value = 1 THEN monthly_charges END), 2) AS avg_charge_churned,
    ROUND(AVG(CASE WHEN churn_value = 0 THEN monthly_charges END), 2) AS avg_charge_active,
    ROUND(AVG(CASE WHEN churn_value = 1 THEN CAST(cltv AS FLOAT) END), 2) AS avg_cltv_churned,
    ROUND(AVG(CASE WHEN churn_value = 0 THEN CAST(cltv AS FLOAT) END), 2) AS avg_cltv_active
FROM telco_churn;


-- Churn by contract and tenure group
SELECT
    contract,
    tenure_group,
    COUNT(*) AS total_customers,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END), 2) AS monthly_revenue_lost
FROM telco_churn
GROUP BY contract, tenure_group
ORDER BY
    CASE contract WHEN 'Month-to-month' THEN 1 WHEN 'One year' THEN 2 ELSE 3 END,
    CASE tenure_group WHEN '0-6 Months' THEN 1 WHEN '6-12 Months' THEN 2 WHEN '1-2 Years' THEN 3 ELSE 4 END;


-- Share of total churn by contract type
SELECT
    contract,
    COUNT(*) AS total_customers,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS churn_rate_pct,
    CAST(ROUND(SUM(churn_value) * 100.0 / SUM(SUM(churn_value)) OVER (), 2) AS DECIMAL(5,2)) AS share_of_churn_pct,
    ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END), 2) AS monthly_revenue_lost
FROM telco_churn
GROUP BY contract
ORDER BY share_of_churn_pct DESC;


-- Fiber optic vs DSL split by tech support
SELECT
    internet_service,
    tech_support,
    COUNT(*) AS total_customers,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END), 2) AS monthly_revenue_lost
FROM telco_churn
WHERE internet_service IN ('Fiber optic', 'DSL')
GROUP BY internet_service, tech_support
ORDER BY internet_service DESC, tech_support ASC;


-- Churn rate and cumulative churn % across tenure months
SELECT
    tenure_months,
    COUNT(*) AS total_customers,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS churn_rate_pct,
    CAST(ROUND(
        SUM(SUM(churn_value)) OVER (ORDER BY tenure_months) * 100.0 / SUM(SUM(churn_value)) OVER (), 2
    ) AS DECIMAL(5,2)) AS cumulative_churn_pct
FROM telco_churn
GROUP BY tenure_months
ORDER BY tenure_months;


-- California regional split (lost revenue vs active revenue remaining)
SELECT
    CASE
        WHEN latitude >= 37.0 THEN 'Northern California'
        WHEN latitude >= 35.0 THEN 'Central California'
        ELSE 'Southern California'
    END AS region,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn_value = 0 THEN 1 ELSE 0 END) AS active_customers,
    ROUND(SUM(CASE WHEN churn_value = 0 THEN monthly_charges ELSE 0 END), 2) AS active_monthly_revenue,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END), 2) AS monthly_revenue_lost
FROM telco_churn
GROUP BY
    CASE
        WHEN latitude >= 37.0 THEN 'Northern California'
        WHEN latitude >= 35.0 THEN 'Central California'
        ELSE 'Southern California'
    END
ORDER BY monthly_revenue_lost DESC;


-- Top 10 cities by monthly revenue lost
SELECT TOP 10
    city,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn_value = 0 THEN 1 ELSE 0 END) AS active_customers,
    ROUND(SUM(CASE WHEN churn_value = 0 THEN monthly_charges ELSE 0 END), 2) AS active_monthly_revenue,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END), 2) AS monthly_revenue_lost
FROM telco_churn
GROUP BY city
ORDER BY monthly_revenue_lost DESC;


-- Top 5 churn reasons by lost monthly revenue
WITH ranked_reasons AS (
    SELECT
        churn_reason,
        COUNT(*) AS churned_customers,
        ROUND(SUM(monthly_charges), 2) AS monthly_revenue_lost,
        CAST(ROUND(SUM(monthly_charges) * 100.0 / SUM(SUM(monthly_charges)) OVER (), 2) AS DECIMAL(5,2)) AS share_of_lost_rev_pct,
        DENSE_RANK() OVER (ORDER BY SUM(monthly_charges) DESC) AS revenue_rank
    FROM telco_churn
    WHERE churn_value = 1
    GROUP BY churn_reason
)
SELECT
    revenue_rank,
    churn_reason,
    churned_customers,
    monthly_revenue_lost,
    share_of_lost_rev_pct
FROM ranked_reasons
WHERE revenue_rank <= 5
ORDER BY revenue_rank;


-- Churn by payment method
SELECT
    payment_method,
    COUNT(*) AS total_customers,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END), 2) AS monthly_revenue_lost
FROM telco_churn
GROUP BY payment_method
ORDER BY churn_rate_pct DESC;


-- Churn by monthly charge tier
SELECT
    monthly_charge_tier,
    COUNT(*) AS total_customers,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END), 2) AS monthly_revenue_lost
FROM telco_churn
GROUP BY monthly_charge_tier
ORDER BY churn_rate_pct DESC;


-- Tech support + online security combined (internet customers only)
SELECT
    tech_support,
    online_security,
    COUNT(*) AS total_customers,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END), 2) AS monthly_revenue_lost
FROM telco_churn
WHERE internet_service IN ('Fiber optic', 'DSL')
GROUP BY tech_support, online_security
ORDER BY churn_rate_pct DESC;


-- Demographic checks: dependents and senior citizens
SELECT
    dependents,
    COUNT(*) AS total_customers,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END), 2) AS monthly_revenue_lost
FROM telco_churn
GROUP BY dependents
ORDER BY churn_rate_pct DESC;

SELECT
    senior_citizen,
    COUNT(*) AS total_customers,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN churn_value = 1 THEN monthly_charges ELSE 0 END), 2) AS monthly_revenue_lost
FROM telco_churn
GROUP BY senior_citizen
ORDER BY churn_rate_pct DESC;


-- Historical churn rate of the high-risk target profile
SELECT
    COUNT(*) AS total_cohort_customers,
    SUM(churn_value) AS churned_customers,
    CAST(ROUND(SUM(churn_value) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS cohort_churn_rate_pct,
    ROUND(AVG(CAST(churn_score AS FLOAT)), 2) AS avg_churn_score
FROM telco_churn
WHERE contract = 'Month-to-month'
  AND internet_service = 'Fiber optic'
  AND tenure_months < 12
  AND tech_support = 'No';


-- Active high-risk customers for retention campaign (227 customers -> Excel ROI model)
SELECT
    COUNT(*) AS active_high_risk_customers,
    ROUND(AVG(monthly_charges), 2) AS avg_monthly_revenue,
    ROUND(SUM(monthly_charges), 2) AS monthly_revenue_at_risk,
    ROUND(SUM(monthly_charges) * 12, 2) AS annualized_revenue_at_risk,
    ROUND(AVG(CAST(churn_score AS FLOAT)), 2) AS avg_churn_score,
    ROUND(AVG(CAST(cltv AS FLOAT)), 2) AS avg_cltv
FROM telco_churn
WHERE churn_value = 0
  AND contract = 'Month-to-month'
  AND internet_service = 'Fiber optic'
  AND tenure_months < 12
  AND tech_support = 'No';


-- Prioritized outreach list for those 227 active customers
SELECT
    customer_id,
    city,
    tenure_months,
    ROUND(monthly_charges, 2) AS monthly_charges,
    churn_score,
    cltv
FROM telco_churn
WHERE churn_value = 0
  AND contract = 'Month-to-month'
  AND internet_service = 'Fiber optic'
  AND tenure_months < 12
  AND tech_support = 'No'
ORDER BY monthly_charges DESC, churn_score DESC, cltv DESC;
