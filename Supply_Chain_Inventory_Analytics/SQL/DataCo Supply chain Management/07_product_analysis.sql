USE supply_chain_analytics;

-- ============================================================
-- 1. OVERALL PRODUCT ANALYSIS
-- ============================================================

-- 1.1 Overall Product Metrics

SELECT
    COUNT(DISTINCT product_card_id) AS total_products,
    COUNT(DISTINCT category_id) AS total_categories,
    COUNT(DISTINCT department_id) AS total_departments,
    SUM(order_item_quantity) AS total_quantity_sold,
    ROUND(SUM(sales), 2) AS total_gross_sales,
    ROUND(SUM(order_item_total), 2) AS total_net_sales,
    ROUND(SUM(order_item_discount), 2) AS total_discount
FROM dataco_orders;


-- 1.2 Average Product Price and Quantity

SELECT
    ROUND(AVG(product_price), 2) AS average_product_price,
    ROUND(AVG(order_item_product_price), 2) AS average_item_price,
    ROUND(AVG(order_item_quantity), 2) AS average_quantity_per_record,
    MAX(order_item_quantity) AS maximum_quantity_per_record,
    MIN(order_item_quantity) AS minimum_quantity_per_record
FROM dataco_orders;


-- ============================================================
-- 2. PRODUCT-LEVEL SALES ANALYSIS
-- ============================================================

-- 2.1 Sales Performance of Each Product

SELECT
    product_card_id,
    product_name,

    COUNT(DISTINCT order_id) AS total_orders,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(SUM(sales), 2) AS total_gross_sales,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    ROUND(SUM(order_item_discount), 2) AS total_discount

FROM dataco_orders
GROUP BY
    product_card_id,
    product_name

ORDER BY total_net_sales DESC;


-- 2.2 Top 10 Best-Selling Products by Net Sales

SELECT
    product_card_id,
    product_name,

    SUM(order_item_quantity) AS total_quantity_sold,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY
    product_card_id,
    product_name

ORDER BY total_net_sales DESC
LIMIT 10;


-- 2.3 Top 10 Products by Quantity Sold

SELECT
    product_card_id,
    product_name,

    SUM(order_item_quantity) AS total_quantity_sold,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY
    product_card_id,
    product_name

ORDER BY total_quantity_sold DESC
LIMIT 10;


-- 2.4 Top 10 Products by Number of Orders

SELECT
    product_card_id,
    product_name,

    COUNT(DISTINCT order_id) AS total_orders,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY
    product_card_id,
    product_name

ORDER BY total_orders DESC
LIMIT 10;


-- ============================================================
-- 3. LOW-PERFORMING PRODUCT ANALYSIS
-- ============================================================

-- 3.1 Bottom 10 Products by Net Sales

SELECT
    product_card_id,
    product_name,

    SUM(order_item_quantity) AS total_quantity_sold,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY
    product_card_id,
    product_name

ORDER BY total_net_sales ASC
LIMIT 10;


-- 3.2 Bottom 10 Products by Quantity Sold

SELECT
    product_card_id,
    product_name,

    SUM(order_item_quantity) AS total_quantity_sold,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY
    product_card_id,
    product_name

ORDER BY total_quantity_sold ASC
LIMIT 10;


-- 3.3 Products with Low Sales and Low Quantity

SELECT
    product_card_id,
    product_name,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY
    product_card_id,
    product_name

HAVING
    SUM(order_item_quantity) <= 10
    AND SUM(order_item_total) < 1000

ORDER BY total_net_sales ASC;


-- ============================================================
-- 4. CATEGORY-LEVEL PRODUCT ANALYSIS
-- ============================================================

-- 4.1 Sales Performance by Category

SELECT
    category_id,
    category_name,

    COUNT(DISTINCT product_card_id) AS total_products,

    SUM(order_item_quantity) AS total_quantity_sold,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY
    category_id,
    category_name

ORDER BY total_net_sales DESC;


-- 4.2 Category Sales Contribution Percentage

SELECT
    category_name,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    ROUND(
        SUM(order_item_total) * 100.0 /
        NULLIF(SUM(SUM(order_item_total)) OVER (), 0),
        2
    ) AS sales_contribution_percentage

FROM dataco_orders
GROUP BY category_name
ORDER BY total_net_sales DESC;


-- 4.3 Top 5 Products Within Each Category

WITH product_sales AS
(
    SELECT
        category_name,
        product_card_id,
        product_name,

        SUM(order_item_quantity) AS total_quantity_sold,

        ROUND(SUM(order_item_total), 2) AS total_net_sales

    FROM dataco_orders

    GROUP BY
        category_name,
        product_card_id,
        product_name
),

ranked_products AS
(
    SELECT
        *,

        DENSE_RANK() OVER
        (
            PARTITION BY category_name
            ORDER BY total_net_sales DESC
        ) AS product_rank

    FROM product_sales
)

SELECT
    category_name,
    product_card_id,
    product_name,
    total_quantity_sold,
    total_net_sales,
    product_rank

FROM ranked_products
WHERE product_rank <= 5
ORDER BY
    category_name,
    product_rank;


-- ============================================================
-- 5. DEPARTMENT-LEVEL PRODUCT ANALYSIS
-- ============================================================

-- 5.1 Sales Performance by Department

SELECT
    department_id,
    department_name,

    COUNT(DISTINCT product_card_id) AS total_products,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY
    department_id,
    department_name

ORDER BY total_net_sales DESC;


-- 5.2 Top Products Within Each Department

WITH department_product_sales AS
(
    SELECT
        department_name,
        product_card_id,
        product_name,

        SUM(order_item_quantity) AS total_quantity_sold,

        ROUND(SUM(order_item_total), 2) AS total_net_sales

    FROM dataco_orders

    GROUP BY
        department_name,
        product_card_id,
        product_name
),

ranked_products AS
(
    SELECT
        *,

        DENSE_RANK() OVER
        (
            PARTITION BY department_name
            ORDER BY total_net_sales DESC
        ) AS product_rank

    FROM department_product_sales
)

SELECT
    department_name,
    product_card_id,
    product_name,
    total_quantity_sold,
    total_net_sales,
    product_rank

FROM ranked_products
WHERE product_rank <= 5
ORDER BY
    department_name,
    product_rank;


-- ============================================================
-- 6. PRODUCT DISCOUNT ANALYSIS
-- ============================================================

-- 6.1 Discount Given to Each Product

SELECT
    product_card_id,
    product_name,

    ROUND(SUM(sales), 2) AS total_gross_sales,

    ROUND(SUM(order_item_discount), 2) AS total_discount,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    ROUND(
        SUM(order_item_discount) * 100.0 /
        NULLIF(SUM(sales), 0),
        2
    ) AS discount_percentage

FROM dataco_orders
GROUP BY
    product_card_id,
    product_name

ORDER BY total_discount DESC
LIMIT 20;


-- 6.2 Products with Highest Discount Percentage

SELECT
    product_card_id,
    product_name,

    ROUND(SUM(sales), 2) AS total_gross_sales,

    ROUND(SUM(order_item_discount), 2) AS total_discount,

    ROUND(
        SUM(order_item_discount) * 100.0 /
        NULLIF(SUM(sales), 0),
        2
    ) AS discount_percentage

FROM dataco_orders
GROUP BY
    product_card_id,
    product_name

HAVING SUM(sales) > 0

ORDER BY discount_percentage DESC
LIMIT 20;


-- ============================================================
-- 7. PRODUCT PRICE ANALYSIS
-- ============================================================

-- 7.1 Products by Average Selling Price

SELECT
    product_card_id,
    product_name,

    ROUND(AVG(order_item_product_price), 2) AS average_item_price,

    ROUND(AVG(product_price), 2) AS average_product_price,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY
    product_card_id,
    product_name

ORDER BY average_item_price DESC
LIMIT 20;


-- 7.2 Product Price Categories

WITH product_prices AS
(
    SELECT
        product_card_id,
        product_name,
        AVG(order_item_product_price) AS average_item_price
    FROM dataco_orders
    GROUP BY
        product_card_id,
        product_name
)

SELECT
    CASE
        WHEN average_item_price < 50 THEN 'Low Price'
        WHEN average_item_price < 200 THEN 'Medium Price'
        WHEN average_item_price < 500 THEN 'High Price'
        ELSE 'Premium Price'
    END AS price_category,

    COUNT(*) AS total_products

FROM product_prices
GROUP BY price_category
ORDER BY total_products DESC;


-- ============================================================
-- 8. PRODUCT MONTHLY SALES ANALYSIS
-- ============================================================

-- 8.1 Monthly Product Sales

SELECT
    DATE_FORMAT(order_date_dateorders, '%Y-%m') AS order_month,

    product_name,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY
    DATE_FORMAT(order_date_dateorders, '%Y-%m'),
    product_name

ORDER BY
    order_month,
    total_net_sales DESC;


-- 8.2 Top 5 Products by Sales Each Month

WITH monthly_product_sales AS
(
    SELECT
        DATE_FORMAT(order_date_dateorders, '%Y-%m') AS order_month,

        product_card_id,
        product_name,

        SUM(order_item_quantity) AS total_quantity_sold,

        ROUND(SUM(order_item_total), 2) AS total_net_sales

    FROM dataco_orders

    GROUP BY
        DATE_FORMAT(order_date_dateorders, '%Y-%m'),
        product_card_id,
        product_name
),

ranked_products AS
(
    SELECT
        *,

        DENSE_RANK() OVER
        (
            PARTITION BY order_month
            ORDER BY total_net_sales DESC
        ) AS product_rank

    FROM monthly_product_sales
)

SELECT
    order_month,
    product_card_id,
    product_name,
    total_quantity_sold,
    total_net_sales,
    product_rank

FROM ranked_products
WHERE product_rank <= 5
ORDER BY
    order_month,
    product_rank;


-- ============================================================
-- 9. PRODUCT PROFITABILITY ANALYSIS
-- ============================================================

-- IMPORTANT:
-- order_profit_per_order has not yet been confirmed as an
-- additive order-item-level measure.
-- Treat the following product-level profit values as
-- provisional until the profit aggregation is validated.


-- 9.1 Product-Level Provisional Profit

SELECT
    product_card_id,
    product_name,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS provisional_profit

FROM dataco_orders
GROUP BY
    product_card_id,
    product_name

ORDER BY provisional_profit DESC
LIMIT 20;


-- 9.2 Products with Negative Provisional Profit

SELECT
    product_card_id,
    product_name,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS provisional_profit

FROM dataco_orders
GROUP BY
    product_card_id,
    product_name

HAVING SUM(order_profit_per_order) < 0

ORDER BY provisional_profit ASC;


-- ============================================================
-- 10. PRODUCT ANALYSIS SUMMARY
-- ============================================================

SELECT
    COUNT(DISTINCT product_card_id) AS total_products,

    COUNT(DISTINCT category_id) AS total_categories,

    COUNT(DISTINCT department_id) AS total_departments,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(SUM(sales), 2) AS total_gross_sales,

    ROUND(SUM(order_item_discount), 2) AS total_discount,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders;

