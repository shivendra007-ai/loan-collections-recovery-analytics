USE loan_collections;

-- ==========================================================
-- LOAN COLLECTIONS & RECOVERY ANALYTICS
-- 25 interview/business queries
-- ==========================================================

-- 1. Total loans and total disbursed amount
SELECT COUNT(*) AS total_loans,
       SUM(loan_amount) AS total_disbursed
FROM loans;

-- 2. Monthly loan disbursement
SELECT DATE_FORMAT(loan_date, '%Y-%m') AS month,
       COUNT(*) AS loans_issued,
       SUM(loan_amount) AS amount_disbursed
FROM loans
GROUP BY DATE_FORMAT(loan_date, '%Y-%m')
ORDER BY month;

-- 3. Customers by risk category
SELECT risk_category, COUNT(*) AS customers
FROM customers
GROUP BY risk_category
ORDER BY customers DESC;

-- 4. Average loan amount by risk category
SELECT risk_category,
       COUNT(*) AS loans,
       ROUND(AVG(loan_amount), 2) AS avg_loan_amount
FROM loans
GROUP BY risk_category;

-- 5. Amount due and amount recovered
SELECT
    ROUND(SUM(e.emi_amount), 2) AS total_due,
    ROUND(COALESCE(SUM(p.amount_paid), 0), 2) AS total_recovered
FROM emi_schedule e
LEFT JOIN payments p ON e.emi_id = p.emi_id;

-- 6. Recovery rate
SELECT
    ROUND(
        100.0 * COALESCE(SUM(p.amount_paid),0) / NULLIF(SUM(e.emi_amount),0),
        2
    ) AS recovery_rate_pct
FROM emi_schedule e
LEFT JOIN payments p ON e.emi_id = p.emi_id;

-- 7. Recovery rate by risk category
SELECT
    l.risk_category,
    ROUND(100.0 * COALESCE(SUM(p.amount_paid),0) / NULLIF(SUM(e.emi_amount),0), 2)
        AS recovery_rate_pct
FROM emi_schedule e
JOIN loans l ON e.loan_id = l.loan_id
LEFT JOIN payments p ON e.emi_id = p.emi_id
GROUP BY l.risk_category
ORDER BY recovery_rate_pct DESC;

-- 8. Find unpaid EMIs
SELECT
    e.emi_id, e.loan_id, e.due_date, e.emi_amount
FROM emi_schedule e
LEFT JOIN payments p ON e.emi_id = p.emi_id
WHERE p.payment_id IS NULL;

-- 9. Find EMIs paid after due date
SELECT
    e.emi_id, e.loan_id, e.due_date, p.payment_date,
    DATEDIFF(p.payment_date, e.due_date) AS days_late
FROM emi_schedule e
JOIN payments p ON e.emi_id = p.emi_id
WHERE p.payment_date > e.due_date
ORDER BY days_late DESC;

-- 10. Average payment delay by risk category
SELECT
    l.risk_category,
    ROUND(AVG(DATEDIFF(p.payment_date, e.due_date)), 2) AS avg_days_late
FROM emi_schedule e
JOIN loans l ON e.loan_id = l.loan_id
JOIN payments p ON e.emi_id = p.emi_id
GROUP BY l.risk_category;

-- 11. Agent productivity
SELECT
    ca.agent_id,
    COUNT(*) AS total_attempts,
    SUM(ca.outcome = 'Paid') AS successful_collections,
    ROUND(100.0 * SUM(ca.outcome = 'Paid') / COUNT(*), 2) AS success_rate_pct
FROM collection_attempts ca
GROUP BY ca.agent_id
ORDER BY success_rate_pct DESC;

-- 12. Rank agents using RANK()
WITH agent_perf AS (
    SELECT
        agent_id,
        COUNT(*) AS attempts,
        SUM(outcome = 'Paid') AS paid_outcomes,
        ROUND(100.0 * SUM(outcome = 'Paid') / COUNT(*), 2) AS success_rate
    FROM collection_attempts
    GROUP BY agent_id
)
SELECT *,
       RANK() OVER (ORDER BY success_rate DESC) AS agent_rank
FROM agent_perf
ORDER BY agent_rank;

-- 13. Agent performance by region
SELECT
    a.region,
    COUNT(ca.attempt_id) AS attempts,
    SUM(ca.outcome = 'Paid') AS successful_attempts,
    ROUND(100.0 * SUM(ca.outcome = 'Paid') / COUNT(ca.attempt_id), 2) AS success_rate
FROM agents a
LEFT JOIN collection_attempts ca ON a.agent_id = ca.agent_id
GROUP BY a.region
ORDER BY success_rate DESC;

-- 14. Outcome distribution
SELECT outcome,
       COUNT(*) AS attempts,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_attempts
FROM collection_attempts
GROUP BY outcome
ORDER BY attempts DESC;

-- 15. Monthly collection performance
SELECT
    DATE_FORMAT(attempt_date, '%Y-%m') AS month,
    COUNT(*) AS attempts,
    SUM(outcome = 'Paid') AS successful_attempts,
    ROUND(100.0 * SUM(outcome = 'Paid') / COUNT(*), 2) AS success_rate
FROM collection_attempts
GROUP BY DATE_FORMAT(attempt_date, '%Y-%m')
ORDER BY month;

-- 16. Month-over-month change using LAG()
WITH monthly AS (
    SELECT
        DATE_FORMAT(attempt_date, '%Y-%m') AS month,
        ROUND(100.0 * SUM(outcome = 'Paid') / COUNT(*), 2) AS success_rate
    FROM collection_attempts
    GROUP BY DATE_FORMAT(attempt_date, '%Y-%m')
)
SELECT
    month,
    success_rate,
    LAG(success_rate) OVER (ORDER BY month) AS previous_month_rate,
    ROUND(success_rate - LAG(success_rate) OVER (ORDER BY month), 2)
        AS mom_change_pct_points
FROM monthly
ORDER BY month;

-- 17. Customers with more than 2 collection attempts
SELECT
    c.customer_id,
    c.risk_category,
    COUNT(ca.attempt_id) AS attempts
FROM customers c
JOIN loans l ON c.customer_id = l.customer_id
JOIN collection_attempts ca ON l.loan_id = ca.loan_id
GROUP BY c.customer_id, c.risk_category
HAVING COUNT(ca.attempt_id) > 2
ORDER BY attempts DESC;

-- 18. High-risk customers with unpaid EMIs
SELECT DISTINCT
    c.customer_id,
    c.city,
    c.region,
    c.monthly_income,
    c.risk_category,
    e.emi_id,
    e.emi_amount
FROM customers c
JOIN loans l ON c.customer_id = l.customer_id
JOIN emi_schedule e ON l.loan_id = e.loan_id
LEFT JOIN payments p ON e.emi_id = p.emi_id
WHERE c.risk_category = 'High'
  AND p.payment_id IS NULL;

-- 19. Collection intensity vs outcome
WITH attempts_per_emi AS (
    SELECT
        emi_id,
        COUNT(*) AS attempts
    FROM collection_attempts
    GROUP BY emi_id
)
SELECT
    CASE
        WHEN attempts = 1 THEN '1 Attempt'
        WHEN attempts BETWEEN 2 AND 3 THEN '2-3 Attempts'
        ELSE '4+ Attempts'
    END AS attempt_bucket,
    COUNT(*) AS emi_count
FROM attempts_per_emi
GROUP BY attempt_bucket
ORDER BY emi_count DESC;

-- 20. Top 10 cities by unpaid EMI amount
SELECT
    c.city,
    ROUND(SUM(e.emi_amount), 2) AS unpaid_amount
FROM customers c
JOIN loans l ON c.customer_id = l.customer_id
JOIN emi_schedule e ON l.loan_id = e.loan_id
LEFT JOIN payments p ON e.emi_id = p.emi_id
WHERE p.payment_id IS NULL
GROUP BY c.city
ORDER BY unpaid_amount DESC
LIMIT 10;

-- 21. Customers whose income is below 30,000 and risk is high
SELECT customer_id, city, monthly_income, risk_category
FROM customers
WHERE monthly_income < 30000
  AND risk_category = 'High'
ORDER BY monthly_income;

-- 22. Agent leaderboard using CTE + window function
WITH perf AS (
    SELECT
        agent_id,
        COUNT(*) AS attempts,
        SUM(outcome = 'Paid') AS paid,
        ROUND(100.0 * SUM(outcome = 'Paid') / COUNT(*), 2) AS success_rate
    FROM collection_attempts
    GROUP BY agent_id
),
ranked AS (
    SELECT *,
           DENSE_RANK() OVER (ORDER BY success_rate DESC) AS rnk
    FROM perf
)
SELECT *
FROM ranked
WHERE rnk <= 10
ORDER BY rnk, agent_id;

-- 23. Identify agents with high activity but low success
WITH perf AS (
    SELECT
        agent_id,
        COUNT(*) AS attempts,
        ROUND(100.0 * SUM(outcome = 'Paid') / COUNT(*), 2) AS success_rate
    FROM collection_attempts
    GROUP BY agent_id
)
SELECT *
FROM perf
WHERE attempts >= 100
  AND success_rate < 25
ORDER BY success_rate;

-- 24. Simple operational KPI view
CREATE OR REPLACE VIEW agent_kpi AS
SELECT
    a.agent_id,
    a.agent_name,
    a.region,
    COUNT(ca.attempt_id) AS attempts,
    SUM(ca.outcome = 'Paid') AS successful_attempts,
    ROUND(100.0 * SUM(ca.outcome = 'Paid') / NULLIF(COUNT(ca.attempt_id),0), 2)
        AS success_rate_pct
FROM agents a
LEFT JOIN collection_attempts ca ON a.agent_id = ca.agent_id
GROUP BY a.agent_id, a.agent_name, a.region;

-- 25. Final business segmentation
SELECT
    c.risk_category,
    CASE
        WHEN c.monthly_income < 30000 THEN 'Low Income'
        WHEN c.monthly_income < 70000 THEN 'Middle Income'
        ELSE 'High Income'
    END AS income_segment,
    COUNT(DISTINCT c.customer_id) AS customers,
    COUNT(DISTINCT l.loan_id) AS loans
FROM customers c
LEFT JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.risk_category,
         CASE
            WHEN c.monthly_income < 30000 THEN 'Low Income'
            WHEN c.monthly_income < 70000 THEN 'Middle Income'
            ELSE 'High Income'
         END
ORDER BY c.risk_category, customers DESC;