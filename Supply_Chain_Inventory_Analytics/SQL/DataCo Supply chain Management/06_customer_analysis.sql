use supply_chain_analytics;

-- ============================================================
-- 1. OVERALL CUSTOMER ANALYSIS
-- ============================================================

-- 1.1 Total Customers, Orders, Sales, and Quantity

SELECT
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(order_item_total), 2) AS total_net_sales,
    SUM(order_item_quantity) AS total_quantity_sold
FROM dataco_orders;


-- 1.2 Average Orders and Sales Per Customer

SELECT
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(
        COUNT(DISTINCT order_id) /
        COUNT(DISTINCT customer_id),
        2
    ) AS average_orders_per_customer,

    ROUND(
        SUM(order_item_total) /
        COUNT(DISTINCT customer_id),
        2
    ) AS average_sales_per_customer

FROM dataco_orders;


-- ============================================================
-- 2. CUSTOMER SEGMENT ANALYSIS
-- ============================================================

-- 2.1 Customer Count by Segment

SELECT
    customer_segment,
    COUNT(DISTINCT customer_id) AS total_customers
FROM dataco_orders
GROUP BY customer_segment
ORDER BY total_customers DESC;


-- 2.2 Sales and Orders by Customer Segment

SELECT
    customer_segment,

    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(
        SUM(order_item_total) /
        COUNT(DISTINCT order_id),
        2
    ) AS average_order_value

FROM dataco_orders
GROUP BY customer_segment
ORDER BY total_net_sales DESC;


-- 2.3 Customer Segment Sales Contribution

SELECT
    customer_segment,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    ROUND(
        SUM(order_item_total) * 100.0 /
        SUM(SUM(order_item_total)) OVER (),
        2
    ) AS sales_contribution_percentage

FROM dataco_orders
GROUP BY customer_segment
ORDER BY total_net_sales DESC;


-- ============================================================
-- 3. CUSTOMER-LEVEL SALES ANALYSIS
-- ============================================================

-- 3.1 Individual Customer Performance

SELECT
    customer_id,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    SUM(order_item_quantity) AS total_quantity_purchased,

    ROUND(
        SUM(order_item_total) /
        COUNT(DISTINCT order_id),
        2
    ) AS average_order_value

FROM dataco_orders
GROUP BY customer_id
ORDER BY total_net_sales DESC;


-- 3.2 Top 10 Customers by Net Sales

SELECT
    customer_id,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    SUM(order_item_quantity) AS total_quantity_purchased

FROM dataco_orders
GROUP BY customer_id
ORDER BY total_net_sales DESC
LIMIT 10;


-- 3.3 Top 10 Customers by Number of Orders

SELECT
    customer_id,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY customer_id
ORDER BY total_orders DESC
LIMIT 10;


-- 3.4 Top 10 Customers by Average Order Value

SELECT
    customer_id,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    ROUND(
        SUM(order_item_total) /
        COUNT(DISTINCT order_id),
        2
    ) AS average_order_value

FROM dataco_orders
GROUP BY customer_id
HAVING COUNT(DISTINCT order_id) >= 2
ORDER BY average_order_value DESC
LIMIT 10;


-- ============================================================
-- 4. CUSTOMER PURCHASE FREQUENCY ANALYSIS
-- ============================================================

-- 4.1 Number of Orders Placed by Each Customer

WITH customer_orders AS
(
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM dataco_orders
    GROUP BY customer_id
)

SELECT
    total_orders,
    COUNT(*) AS number_of_customers
FROM customer_orders
GROUP BY total_orders
ORDER BY total_orders;


-- 4.2 Customer Purchase Frequency Categories

WITH customer_orders AS
(
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM dataco_orders
    GROUP BY customer_id
)

SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-Time Customer'
        WHEN total_orders BETWEEN 2 AND 5 THEN 'Occasional Customer'
        WHEN total_orders BETWEEN 6 AND 10 THEN 'Regular Customer'
        ELSE 'Frequent Customer'
    END AS customer_frequency,

    COUNT(*) AS total_customers

FROM customer_orders
GROUP BY customer_frequency
ORDER BY total_customers DESC;


-- 4.3 Repeat Customer Analysis

WITH customer_orders AS
(
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM dataco_orders
    GROUP BY customer_id
)

SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,

    COUNT(*) AS total_customers

FROM customer_orders
GROUP BY customer_type;


-- ============================================================
-- 5. CUSTOMER MONTHLY ANALYSIS
-- ============================================================

-- 5.1 Monthly Active Customers

SELECT
    DATE_FORMAT(order_date_dateorders, '%Y-%m') AS order_month,

    COUNT(DISTINCT customer_id) AS active_customers,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY DATE_FORMAT(order_date_dateorders, '%Y-%m')
ORDER BY order_month;


-- 5.2 Monthly New and Returning Customers

WITH customer_first_order AS
(
    SELECT
        customer_id,
        MIN(DATE(order_date_dateorders)) AS first_order_date
    FROM dataco_orders
    GROUP BY customer_id
),

monthly_customer_activity AS
(
    SELECT DISTINCT
        customer_id,
        DATE_FORMAT(order_date_dateorders, '%Y-%m') AS order_month,
        DATE_FORMAT(
            DATE(order_date_dateorders),
            '%Y-%m'
        ) AS activity_month
    FROM dataco_orders
)

SELECT
    mca.order_month,

    COUNT(DISTINCT
        CASE
            WHEN DATE_FORMAT(cfo.first_order_date, '%Y-%m')
                 = mca.order_month
            THEN mca.customer_id
        END
    ) AS new_customers,

    COUNT(DISTINCT
        CASE
            WHEN DATE_FORMAT(cfo.first_order_date, '%Y-%m')
                 < mca.order_month
            THEN mca.customer_id
        END
    ) AS returning_customers

FROM monthly_customer_activity mca

JOIN customer_first_order cfo
    ON mca.customer_id = cfo.customer_id

GROUP BY mca.order_month
ORDER BY mca.order_month;


-- ============================================================
-- 6. CUSTOMER GEOGRAPHICAL ANALYSIS
-- ============================================================

-- 6.1 Customer Distribution by Country

SELECT
    customer_country,

    COUNT(DISTINCT customer_id) AS total_customers,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY customer_country
ORDER BY total_customers DESC;


-- 6.2 Top 10 Customer Cities by Sales

SELECT
    customer_city,
    customer_state,
    customer_country,

    COUNT(DISTINCT customer_id) AS total_customers,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY
    customer_city,
    customer_state,
    customer_country

ORDER BY total_net_sales DESC
LIMIT 10;


-- 6.3 Customer Distribution by State

SELECT
    customer_state,
    customer_country,

    COUNT(DISTINCT customer_id) AS total_customers,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY
    customer_state,
    customer_country

ORDER BY total_customers DESC
LIMIT 20;


-- ============================================================
-- 7. CUSTOMER DISCOUNT ANALYSIS
-- ============================================================

-- 7.1 Discount Received by Customer Segment

SELECT
    customer_segment,

    ROUND(SUM(order_item_discount), 2) AS total_discount,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    ROUND(
        SUM(order_item_discount) * 100.0 /
        NULLIF(SUM(sales), 0),
        2
    ) AS discount_percentage

FROM dataco_orders
GROUP BY customer_segment
ORDER BY total_discount DESC;


-- 7.2 Top 10 Customers Receiving Highest Discounts

SELECT
    customer_id,

    ROUND(SUM(order_item_discount), 2) AS total_discount,

    ROUND(SUM(sales), 2) AS total_gross_sales,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY customer_id
ORDER BY total_discount DESC
LIMIT 10;


-- ============================================================
-- 8. CUSTOMER PROFITABILITY ANALYSIS
-- ============================================================

-- IMPORTANT:
-- order_profit_per_order matches benefit_per_order in the
-- dataset, but its aggregation behavior has not yet been
-- validated. These results are provisional.
--
-- Do not treat the following SUM as confirmed customer profit
-- until we check whether order-level profit is repeated across
-- multiple order-item records.


-- 8.1 Customer-Level Provisional Profit

SELECT
    customer_id,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS provisional_profit

FROM dataco_orders
GROUP BY customer_id
ORDER BY provisional_profit DESC
LIMIT 10;


-- 8.2 Customers with Negative Provisional Profit

SELECT
    customer_id,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS provisional_profit

FROM dataco_orders
GROUP BY customer_id
HAVING SUM(order_profit_per_order) < 0
ORDER BY provisional_profit;


-- ============================================================
-- 9. CUSTOMER ANALYSIS SUMMARY
-- ============================================================

SELECT
    COUNT(DISTINCT customer_id) AS total_customers,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    ROUND(
        SUM(order_item_total) /
        COUNT(DISTINCT customer_id),
        2
    ) AS average_sales_per_customer,

    ROUND(
        COUNT(DISTINCT order_id) /
        COUNT(DISTINCT customer_id),
        2
    ) AS average_orders_per_customer,

    SUM(order_item_quantity) AS total_quantity_sold

FROM dataco_orders;
