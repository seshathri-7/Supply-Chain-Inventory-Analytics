use supply_chain_analytics;


-- ============================================================
-- 1. OVERALL SALES PERFORMANCE
-- ============================================================

-- 1.1 Overall sales, discount and profit

SELECT
    ROUND(SUM(sales), 2) AS gross_sales,
    ROUND(SUM(order_item_discount), 2) AS total_discount,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit
FROM dataco_orders;


-- 1.2 Overall sales and profitability metrics

SELECT
    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit,

    ROUND(
        SUM(order_profit_per_order) /
        NULLIF(SUM(order_item_total), 0) * 100,
        2
    ) AS profit_margin_percentage,

    ROUND(
        SUM(order_item_discount) /
        NULLIF(SUM(sales), 0) * 100,
        2
    ) AS discount_percentage

FROM dataco_orders;


-- 1.3 Average sales and profit per order-item record

SELECT
    ROUND(AVG(sales), 2) AS average_gross_sales,

    ROUND(AVG(order_item_total), 2) AS average_net_sales,

    ROUND(AVG(order_profit_per_order), 2) AS average_profit_per_record

FROM dataco_orders;


-- 1.4 Average Order Value

SELECT
    ROUND(
        SUM(order_item_total) /
        NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS average_order_value

FROM dataco_orders;


-- ============================================================
-- 2. YEARLY SALES ANALYSIS
-- ============================================================

-- 2.1 Yearly sales performance

SELECT
    YEAR(order_date_dateorders) AS order_year,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY YEAR(order_date_dateorders)

ORDER BY order_year;


-- 2.2 Yearly sales growth

WITH yearly_sales AS (
    SELECT
        YEAR(order_date_dateorders) AS order_year,

        SUM(order_item_total) AS net_sales

    FROM dataco_orders

    GROUP BY YEAR(order_date_dateorders)
),

sales_growth AS (
    SELECT
        order_year,
        net_sales,

        LAG(net_sales) OVER (
            ORDER BY order_year
        ) AS previous_year_sales

    FROM yearly_sales
)

SELECT
    order_year,

    ROUND(net_sales, 2) AS current_year_sales,

    ROUND(previous_year_sales, 2) AS previous_year_sales,

    ROUND(
        (net_sales - previous_year_sales) /
        NULLIF(previous_year_sales, 0) * 100,
        2
    ) AS sales_growth_percentage

FROM sales_growth

ORDER BY order_year;


-- ============================================================
-- 3. MONTHLY SALES ANALYSIS
-- ============================================================

-- 3.1 Monthly sales and profit

SELECT
    DATE_FORMAT(order_date_dateorders, '%Y-%m') AS sales_month,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY DATE_FORMAT(order_date_dateorders, '%Y-%m')

ORDER BY sales_month;


-- 3.2 Monthly sales growth

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(
            order_date_dateorders,
            '%Y-%m'
        ) AS sales_month,

        SUM(order_item_total) AS net_sales

    FROM dataco_orders

    GROUP BY DATE_FORMAT(
        order_date_dateorders,
        '%Y-%m'
    )
),

sales_growth AS (
    SELECT
        sales_month,
        net_sales,

        LAG(net_sales) OVER (
            ORDER BY sales_month
        ) AS previous_month_sales

    FROM monthly_sales
)

SELECT
    sales_month,

    ROUND(net_sales, 2) AS current_month_sales,

    ROUND(previous_month_sales, 2) AS previous_month_sales,

    ROUND(
        (net_sales - previous_month_sales) /
        NULLIF(previous_month_sales, 0) * 100,
        2
    ) AS monthly_growth_percentage

FROM sales_growth

ORDER BY sales_month;


-- ============================================================
-- 4. CATEGORY-WISE SALES ANALYSIS
-- ============================================================

-- 4.1 Sales by product category

SELECT
    category_name,

    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY category_name

ORDER BY net_sales DESC;


-- 4.2 Category-wise sales contribution

WITH category_sales AS (
    SELECT
        category_name,

        SUM(order_item_total) AS net_sales

    FROM dataco_orders

    GROUP BY category_name
)

SELECT
    category_name,

    ROUND(net_sales, 2) AS net_sales,

    ROUND(
        net_sales /
        NULLIF(SUM(net_sales) OVER (), 0) * 100,
        2
    ) AS sales_contribution_percentage

FROM category_sales

ORDER BY net_sales DESC;


-- 4.3 Category-wise profit margin

SELECT
    category_name,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit,

    ROUND(
        SUM(order_profit_per_order) /
        NULLIF(SUM(order_item_total), 0) * 100,
        2
    ) AS profit_margin_percentage

FROM dataco_orders

GROUP BY category_name

ORDER BY profit_margin_percentage DESC;


-- ============================================================
-- 5. DEPARTMENT-WISE SALES ANALYSIS
-- ============================================================

-- 5.1 Sales and profit by department

SELECT
    department_name,

    COUNT(DISTINCT order_id) AS total_orders,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY department_name

ORDER BY net_sales DESC;


-- 5.2 Department-wise profit margin

SELECT
    department_name,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit,

    ROUND(
        SUM(order_profit_per_order) /
        NULLIF(SUM(order_item_total), 0) * 100,
        2
    ) AS profit_margin_percentage

FROM dataco_orders

GROUP BY department_name

ORDER BY profit_margin_percentage DESC;


-- ============================================================
-- 6. PRODUCT-WISE SALES ANALYSIS
-- ============================================================

-- 6.1 Top 10 products by net sales

SELECT
    product_card_id,

    product_name,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY
    product_card_id,
    product_name

ORDER BY net_sales DESC

LIMIT 10;


-- 6.2 Top 10 products by profit

SELECT
    product_card_id,

    product_name,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY
    product_card_id,
    product_name

ORDER BY total_profit DESC

LIMIT 10;


-- 6.3 Bottom 10 products by profit

SELECT
    product_card_id,

    product_name,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY
    product_card_id,
    product_name

ORDER BY total_profit ASC

LIMIT 10;


-- 6.4 Products generating negative profit

SELECT
    product_card_id,

    product_name,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY
    product_card_id,
    product_name

HAVING SUM(order_profit_per_order) < 0

ORDER BY total_profit ASC;


-- ============================================================
-- 7. CUSTOMER SEGMENT SALES ANALYSIS
-- ============================================================

-- 7.1 Sales by customer segment

SELECT
    customer_segment,

    COUNT(DISTINCT customer_id) AS total_customers,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY customer_segment

ORDER BY net_sales DESC;


-- 7.2 Profit margin by customer segment

SELECT
    customer_segment,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit,

    ROUND(
        SUM(order_profit_per_order) /
        NULLIF(SUM(order_item_total), 0) * 100,
        2
    ) AS profit_margin_percentage

FROM dataco_orders

GROUP BY customer_segment

ORDER BY profit_margin_percentage DESC;


-- ============================================================
-- 8. MARKET-WISE SALES ANALYSIS
-- ============================================================

-- 8.1 Sales and profit by market

SELECT
    market,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY market

ORDER BY net_sales DESC;


-- 8.2 Market-wise profit margin

SELECT
    market,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit,

    ROUND(
        SUM(order_profit_per_order) /
        NULLIF(SUM(order_item_total), 0) * 100,
        2
    ) AS profit_margin_percentage

FROM dataco_orders

GROUP BY market

ORDER BY profit_margin_percentage DESC;


-- ============================================================
-- 9. COUNTRY-WISE SALES ANALYSIS
-- ============================================================

-- 9.1 Top 10 countries by net sales

SELECT
    order_country,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY order_country

ORDER BY net_sales DESC

LIMIT 10;


-- 9.2 Country-wise profit margin

SELECT
    order_country,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit,

    ROUND(
        SUM(order_profit_per_order) /
        NULLIF(SUM(order_item_total), 0) * 100,
        2
    ) AS profit_margin_percentage

FROM dataco_orders

GROUP BY order_country

ORDER BY profit_margin_percentage DESC;


-- ============================================================
-- 10. REGIONAL SALES ANALYSIS
-- ============================================================

-- 10.1 Sales by order region

SELECT
    order_region,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY order_region

ORDER BY net_sales DESC;


-- 10.2 Top 10 states by net sales

SELECT
    order_state,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY order_state

ORDER BY net_sales DESC

LIMIT 10;


-- ============================================================
-- 11. DISCOUNT ANALYSIS
-- ============================================================

-- 11.1 Overall discount performance

SELECT
    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_discount), 2) AS total_discount,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(
        SUM(order_item_discount) /
        NULLIF(SUM(sales), 0) * 100,
        2
    ) AS discount_percentage

FROM dataco_orders;


-- 11.2 Average discount per order-item record

SELECT
    ROUND(AVG(order_item_discount), 2) AS average_discount,

    ROUND(AVG(order_item_discount_rate), 2) AS average_discount_rate

FROM dataco_orders;


-- 11.3 Sales and profit by discount rate

SELECT
    ROUND(order_item_discount_rate, 2) AS discount_rate,

    COUNT(*) AS total_order_item_records,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY ROUND(order_item_discount_rate, 2)

ORDER BY discount_rate;


-- 11.4 Discount impact on profitability

SELECT
    CASE
        WHEN order_item_discount_rate = 0
            THEN 'No Discount'

        WHEN order_item_discount_rate <= 0.10
            THEN 'Low Discount'

        WHEN order_item_discount_rate <= 0.20
            THEN 'Medium Discount'

        ELSE 'High Discount'
    END AS discount_category,

    COUNT(*) AS total_order_item_records,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit,

    ROUND(
        SUM(order_profit_per_order) /
        NULLIF(SUM(order_item_total), 0) * 100,
        2
    ) AS profit_margin_percentage

FROM dataco_orders

GROUP BY discount_category

ORDER BY net_sales DESC;


-- ============================================================
-- 12. SALES PERFORMANCE BY SHIPPING MODE
-- ============================================================

SELECT
    shipping_mode,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY shipping_mode

ORDER BY net_sales DESC;


-- ============================================================
-- 13. HIGH-VALUE ORDER ANALYSIS
-- ============================================================

-- 13.1 Top 10 orders by net sales

SELECT
    order_id,

    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_discount), 2) AS total_discount,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY order_id

ORDER BY net_sales DESC

LIMIT 10;


-- 13.2 Orders generating negative profit

SELECT
    order_id,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY order_id

HAVING SUM(order_profit_per_order) < 0

ORDER BY total_profit ASC;


-- ============================================================
-- 14. SALES AND PROFIT CONTRIBUTION
-- ============================================================

-- 14.1 Gross sales versus net sales by category

SELECT
    category_name,

    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_discount), 2) AS total_discount,

    ROUND(SUM(order_item_total), 2) AS net_sales

FROM dataco_orders

GROUP BY category_name

ORDER BY net_sales DESC;


-- 14.2 Profit contribution by category

WITH category_profit AS (
    SELECT
        category_name,

        SUM(order_profit_per_order) AS total_profit

    FROM dataco_orders

    GROUP BY category_name
)

SELECT
    category_name,

    ROUND(total_profit, 2) AS total_profit,

    ROUND(
        total_profit /
        NULLIF(SUM(total_profit) OVER (), 0) * 100,
        2
    ) AS profit_contribution_percentage

FROM category_profit

ORDER BY total_profit DESC;


-- ============================================================
-- 15. FINAL SALES PERFORMANCE SUMMARY
-- ============================================================

SELECT
    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(DISTINCT customer_id) AS total_customers,

    COUNT(DISTINCT product_card_id) AS total_products,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_discount), 2) AS total_discount,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit,

    ROUND(
        SUM(order_profit_per_order) /
        NULLIF(SUM(order_item_total), 0) * 100,
        2
    ) AS profit_margin_percentage,

    ROUND(
        SUM(order_item_total) /
        NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS average_order_value

FROM dataco_orders;
