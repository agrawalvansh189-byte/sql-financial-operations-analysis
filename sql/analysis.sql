-- 1. Monthly revenue and contribution trend
WITH monthly AS (
    SELECT
        strftime('%Y-%m', transaction_date) AS month,
        SUM(fee_revenue_gbp) AS fee_revenue_gbp,
        SUM(direct_cost_gbp) AS direct_cost_gbp,
        SUM(fee_revenue_gbp - direct_cost_gbp) AS contribution_gbp,
        COUNT(*) AS transactions
    FROM transactions
    GROUP BY 1
)
SELECT
    month,
    ROUND(fee_revenue_gbp, 2) AS fee_revenue_gbp,
    ROUND(contribution_gbp, 2) AS contribution_gbp,
    transactions,
    ROUND(
        100.0 * (fee_revenue_gbp - LAG(fee_revenue_gbp) OVER (ORDER BY month))
        / NULLIF(LAG(fee_revenue_gbp) OVER (ORDER BY month), 0), 2
    ) AS month_on_month_revenue_growth_pct
FROM monthly
ORDER BY month;

-- 2. Market profitability
SELECT
    market,
    COUNT(*) AS transactions,
    ROUND(SUM(transaction_value_gbp), 2) AS transaction_value_gbp,
    ROUND(SUM(fee_revenue_gbp), 2) AS fee_revenue_gbp,
    ROUND(SUM(fee_revenue_gbp - direct_cost_gbp), 2) AS contribution_gbp,
    ROUND(
        100.0 * SUM(fee_revenue_gbp - direct_cost_gbp)
        / NULLIF(SUM(fee_revenue_gbp), 0), 2
    ) AS contribution_margin_pct
FROM transactions
GROUP BY market
ORDER BY contribution_gbp DESC;

-- 3. Failed-transaction analysis
SELECT
    market,
    product,
    COUNT(*) AS transactions,
    SUM(CASE WHEN status = 'Failed' THEN 1 ELSE 0 END) AS failed_transactions,
    ROUND(
        100.0 * SUM(CASE WHEN status = 'Failed' THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS failure_rate_pct
FROM transactions
GROUP BY market, product
HAVING COUNT(*) >= 50
ORDER BY failure_rate_pct DESC;

-- 4. Customer segmentation using a window function
WITH customer_metrics AS (
    SELECT
        customer_id,
        COUNT(*) AS transaction_count,
        SUM(transaction_value_gbp) AS transaction_value_gbp,
        SUM(fee_revenue_gbp - direct_cost_gbp) AS contribution_gbp
    FROM transactions
    WHERE status = 'Completed'
    GROUP BY customer_id
),
ranked AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY contribution_gbp DESC) AS contribution_quartile
    FROM customer_metrics
)
SELECT
    contribution_quartile,
    COUNT(*) AS customers,
    ROUND(AVG(transaction_count), 1) AS average_transactions,
    ROUND(AVG(transaction_value_gbp), 2) AS average_transaction_value_gbp,
    ROUND(SUM(contribution_gbp), 2) AS total_contribution_gbp
FROM ranked
GROUP BY contribution_quartile
ORDER BY contribution_quartile;

-- 5. Acquisition-channel economics
SELECT
    acquisition_channel,
    COUNT(DISTINCT customer_id) AS customers,
    COUNT(*) AS transactions,
    ROUND(SUM(fee_revenue_gbp), 2) AS fee_revenue_gbp,
    ROUND(SUM(fee_revenue_gbp - direct_cost_gbp), 2) AS contribution_gbp,
    ROUND(
        SUM(fee_revenue_gbp - direct_cost_gbp)
        / NULLIF(COUNT(DISTINCT customer_id), 0), 2
    ) AS contribution_per_customer_gbp
FROM transactions
GROUP BY acquisition_channel
ORDER BY contribution_per_customer_gbp DESC;
