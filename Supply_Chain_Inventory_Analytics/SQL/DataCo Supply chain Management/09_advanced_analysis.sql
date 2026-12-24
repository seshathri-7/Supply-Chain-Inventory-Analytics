use supply_chain_analytics;


-- ============================================================
-- 1. ADVANCED BUSINESS PERFORMANCE ANALYSIS
-- ============================================================

-- 1.1 Overall Business Performance Using CTE

WITH business_summary AS
(
    SELECT
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(DISTINCT customer_id) AS total_customers,
        COUNT(DISTINCT product_card_id) AS total_products,

        SUM(order_item_quantity) AS total_quantity_sold,

        SUM(sales) AS gross_sales,

        SUM(order_item_discount) AS total_discount,

        SUM(order_item_total) AS net_sales

    FROM dataco_orders
)

SELECT
    total_orders,
    total_customers,
    total_products,
    total_quantity_sold,

    ROUND(gross_sales, 2) AS gross_sales,

    ROUND(total_discount, 2) AS total_discount,

    ROUND(net_sales, 2) AS net_sales,

    ROUND(
        net_sales / NULLIF(total_orders, 0),
        2
    ) AS average_order_value

FROM business_summary;


-- ============================================================
-- 2. WINDOW FUNCTION ANALYSIS
-- ============================================================

-- 2.1 Rank Products Based on Sales

WITH product_sales AS
(
    SELECT
        product_card_id,
        product_name,

        SUM(order_item_quantity) AS total_quantity_sold,

        SUM(order_item_total) AS total_net_sales

    FROM dataco_orders

    GROUP BY
        product_card_id,
        product_name
)

SELECT
    product_card_id,
    product_name,

    total_quantity_sold,

    ROUND(total_net_sales, 2) AS total_net_sales,

    RANK() OVER (
        ORDER BY total_net_sales DESC
    ) AS sales_rank,

    DENSE_RANK() OVER (
        ORDER BY total_net_sales DESC
    ) AS dense_sales_rank,

    ROW_NUMBER() OVER (
        ORDER BY total_net_sales DESC
    ) AS row_number_rank

FROM product_sales
ORDER BY total_net_sales DESC;


-- 2.2 Rank Customers Based on Sales

WITH customer_sales AS
(
    SELECT
        customer_id,

        COUNT(DISTINCT order_id) AS total_orders,

        SUM(order_item_total) AS total_net_sales

    FROM dataco_orders

    GROUP BY customer_id
)

SELECT
    customer_id,
    total_orders,

    ROUND(total_net_sales, 2) AS total_net_sales,

    RANK() OVER (
        ORDER BY total_net_sales DESC
    ) AS customer_sales_rank

FROM customer_sales
ORDER BY total_net_sales DESC;


-- 2.3 Rank Categories Within Each Department

WITH category_sales AS
(
    SELECT
        department_name,
        category_name,

        SUM(order_item_total) AS total_net_sales

    FROM dataco_orders

    GROUP BY
        department_name,
        category_name
)

SELECT
    department_name,
    category_name,

    ROUND(total_net_sales, 2) AS total_net_sales,

    DENSE_RANK() OVER
    (
        PARTITION BY department_name
        ORDER BY total_net_sales DESC
    ) AS category_rank

FROM category_sales
ORDER BY
    department_name,
    category_rank;


-- ============================================================
-- 3. MONTHLY SALES GROWTH ANALYSIS
-- ============================================================

-- 3.1 Month-over-Month Sales Growth

WITH monthly_sales AS
(
    SELECT
        DATE_FORMAT(order_date_dateorders, '%Y-%m')
            AS order_month,

        SUM(order_item_total) AS monthly_net_sales

    FROM dataco_orders

    GROUP BY DATE_FORMAT(order_date_dateorders, '%Y-%m')
),

sales_comparison AS
(
    SELECT
        order_month,
        monthly_net_sales,

        LAG(monthly_net_sales) OVER
        (
            ORDER BY order_month
        ) AS previous_month_sales

    FROM monthly_sales
)

SELECT
    order_month,

    ROUND(monthly_net_sales, 2) AS current_month_sales,

    ROUND(previous_month_sales, 2) AS previous_month_sales,

    ROUND(
        monthly_net_sales - previous_month_sales,
        2
    ) AS sales_difference,

    ROUND(
        (
            monthly_net_sales - previous_month_sales
        ) * 100.0 /
        NULLIF(previous_month_sales, 0),
        2
    ) AS mom_growth_percentage

FROM sales_comparison
ORDER BY order_month;


-- 3.2 Year-over-Year Sales Growth

WITH yearly_sales AS
(
    SELECT
        YEAR(order_date_dateorders) AS order_year,

        SUM(order_item_total) AS yearly_net_sales

    FROM dataco_orders

    GROUP BY YEAR(order_date_dateorders)
),

yearly_comparison AS
(
    SELECT
        order_year,
        yearly_net_sales,

        LAG(yearly_net_sales) OVER
        (
            ORDER BY order_year
        ) AS previous_year_sales

    FROM yearly_sales
)

SELECT
    order_year,

    ROUND(yearly_net_sales, 2) AS current_year_sales,

    ROUND(previous_year_sales, 2) AS previous_year_sales,

    ROUND(
        yearly_net_sales - previous_year_sales,
        2
    ) AS sales_difference,

    ROUND(
        (
            yearly_net_sales - previous_year_sales
        ) * 100.0 /
        NULLIF(previous_year_sales, 0),
        2
    ) AS yoy_growth_percentage

FROM yearly_comparison
ORDER BY order_year;


-- ============================================================
-- 4. RUNNING TOTAL AND CUMULATIVE ANALYSIS
-- ============================================================

-- 4.1 Monthly Cumulative Sales

WITH monthly_sales AS
(
    SELECT
        DATE_FORMAT(order_date_dateorders, '%Y-%m')
            AS order_month,

        SUM(order_item_total) AS monthly_net_sales

    FROM dataco_orders

    GROUP BY DATE_FORMAT(order_date_dateorders, '%Y-%m')
)

SELECT
    order_month,

    ROUND(monthly_net_sales, 2) AS monthly_net_sales,

    ROUND(
        SUM(monthly_net_sales) OVER
        (
            ORDER BY order_month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS cumulative_sales

FROM monthly_sales
ORDER BY order_month;


-- 4.2 Customer Sales Contribution

WITH customer_sales AS
(
    SELECT
        customer_id,

        SUM(order_item_total) AS total_net_sales

    FROM dataco_orders

    GROUP BY customer_id
)

SELECT
    customer_id,

    ROUND(total_net_sales, 2) AS total_net_sales,

    ROUND(
        SUM(total_net_sales) OVER
        (
            ORDER BY total_net_sales DESC
        ),
        2
    ) AS cumulative_customer_sales,

    ROUND(
        SUM(total_net_sales) OVER (),
        2
    ) AS overall_sales

FROM customer_sales
ORDER BY total_net_sales DESC;


-- ============================================================
-- 5. TOP-N PERFORMANCE ANALYSIS
-- ============================================================

-- 5.1 Top 3 Products in Each Category

WITH product_sales AS
(
    SELECT
        category_name,
        product_card_id,
        product_name,

        SUM(order_item_total) AS total_net_sales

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

        ROW_NUMBER() OVER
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

    ROUND(total_net_sales, 2) AS total_net_sales,

    product_rank

FROM ranked_products
WHERE product_rank <= 3
ORDER BY
    category_name,
    product_rank;


-- 5.2 Top 3 Customers in Each Customer Segment

WITH customer_sales AS
(
    SELECT
        customer_id,
        customer_segment,

        SUM(order_item_total) AS total_net_sales

    FROM dataco_orders

    GROUP BY
        customer_id,
        customer_segment
),

ranked_customers AS
(
    SELECT
        *,

        ROW_NUMBER() OVER
        (
            PARTITION BY customer_segment
            ORDER BY total_net_sales DESC
        ) AS customer_rank

    FROM customer_sales
)

SELECT
    customer_segment,
    customer_id,

    ROUND(total_net_sales, 2) AS total_net_sales,

    customer_rank

FROM ranked_customers
WHERE customer_rank <= 3
ORDER BY
    customer_segment,
    customer_rank;


-- ============================================================
-- 6. CUSTOMER BEHAVIOR ADVANCED ANALYSIS
-- ============================================================

-- 6.1 Customer Order Frequency and Value

WITH customer_metrics AS
(
    SELECT
        customer_id,

        COUNT(DISTINCT order_id) AS total_orders,

        SUM(order_item_total) AS total_net_sales

    FROM dataco_orders

    GROUP BY customer_id
)

SELECT
    customer_id,
    total_orders,

    ROUND(total_net_sales, 2) AS total_net_sales,

    ROUND(
        total_net_sales /
        NULLIF(total_orders, 0),
        2
    ) AS average_order_value,

    CASE
        WHEN total_orders >= 10 THEN 'High Frequency'
        WHEN total_orders >= 5 THEN 'Medium Frequency'
        WHEN total_orders >= 2 THEN 'Low Frequency'
        ELSE 'One-Time Customer'
    END AS customer_frequency

FROM customer_metrics
ORDER BY total_net_sales DESC;


-- 6.2 Customer Sales Contribution Percentage

WITH customer_sales AS
(
    SELECT
        customer_id,

        SUM(order_item_total) AS total_net_sales

    FROM dataco_orders

    GROUP BY customer_id
)

SELECT
    customer_id,

    ROUND(total_net_sales, 2) AS total_net_sales,

    ROUND(
        total_net_sales * 100.0 /
        NULLIF(SUM(total_net_sales) OVER (), 0),
        2
    ) AS sales_contribution_percentage

FROM customer_sales
ORDER BY total_net_sales DESC;


-- ============================================================
-- 7. PRODUCT PERFORMANCE ADVANCED ANALYSIS
-- ============================================================

-- 7.1 Product Sales Compared with Category Average

WITH product_sales AS
(
    SELECT
        category_name,
        product_card_id,
        product_name,

        SUM(order_item_total) AS total_net_sales

    FROM dataco_orders

    GROUP BY
        category_name,
        product_card_id,
        product_name
),

category_average AS
(
    SELECT
        category_name,

        AVG(total_net_sales) AS average_product_sales

    FROM product_sales

    GROUP BY category_name
)

SELECT
    p.category_name,
    p.product_card_id,
    p.product_name,

    ROUND(p.total_net_sales, 2) AS product_net_sales,

    ROUND(c.average_product_sales, 2)
        AS category_average_sales,

    CASE
        WHEN p.total_net_sales > c.average_product_sales
        THEN 'Above Category Average'

        WHEN p.total_net_sales < c.average_product_sales
        THEN 'Below Category Average'

        ELSE 'Equal to Category Average'
    END AS product_performance

FROM product_sales p

JOIN category_average c
    ON p.category_name = c.category_name

ORDER BY p.total_net_sales DESC;


-- 7.2 Product Sales Ranking Within Each Department

WITH product_sales AS
(
    SELECT
        department_name,
        product_card_id,
        product_name,

        SUM(order_item_quantity) AS total_quantity_sold,

        SUM(order_item_total) AS total_net_sales

    FROM dataco_orders

    GROUP BY
        department_name,
        product_card_id,
        product_name
)

SELECT
    department_name,
    product_card_id,
    product_name,

    total_quantity_sold,

    ROUND(total_net_sales, 2) AS total_net_sales,

    DENSE_RANK() OVER
    (
        PARTITION BY department_name
        ORDER BY total_net_sales DESC
    ) AS department_product_rank

FROM product_sales
ORDER BY
    department_name,
    department_product_rank;


-- ============================================================
-- 8. SHIPPING PERFORMANCE ADVANCED ANALYSIS
-- ============================================================

-- 8.1 Rank Shipping Modes by Delay Percentage

WITH order_shipping AS
(
    SELECT DISTINCT
        order_id,
        shipping_mode,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
),

shipping_performance AS
(
    SELECT
        shipping_mode,

        COUNT(*) AS total_orders,

        COUNT(
            CASE
                WHEN days_for_shipping_real >
                     days_for_shipment_scheduled
                THEN 1
            END
        ) AS delayed_orders

    FROM order_shipping
    GROUP BY shipping_mode
)

SELECT
    shipping_mode,
    total_orders,
    delayed_orders,

    ROUND(
        delayed_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS delayed_order_percentage,

    DENSE_RANK() OVER
    (
        ORDER BY
            delayed_orders * 100.0 /
            NULLIF(total_orders, 0) DESC
    ) AS delay_rank

FROM shipping_performance
ORDER BY delay_rank;


-- 8.2 Rank Regions by Shipping Delay

WITH order_shipping AS
(
    SELECT DISTINCT
        order_id,
        order_region,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
),

region_performance AS
(
    SELECT
        order_region,

        COUNT(*) AS total_orders,

        COUNT(
            CASE
                WHEN days_for_shipping_real >
                     days_for_shipment_scheduled
                THEN 1
            END
        ) AS delayed_orders

    FROM order_shipping
    GROUP BY order_region
)

SELECT
    order_region,
    total_orders,
    delayed_orders,

    ROUND(
        delayed_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS delayed_order_percentage,

    DENSE_RANK() OVER
    (
        ORDER BY
            delayed_orders * 100.0 /
            NULLIF(total_orders, 0) DESC
    ) AS region_delay_rank

FROM region_performance
ORDER BY region_delay_rank;


-- ============================================================
-- 9. ADVANCED SALES AND DISCOUNT ANALYSIS
-- ============================================================

-- 9.1 Identify High-Discount Sales Records

SELECT
    order_id,
    product_card_id,
    product_name,

    ROUND(sales, 2) AS gross_sales,

    ROUND(order_item_discount, 2) AS discount,

    ROUND(order_item_total, 2) AS net_sales,

    ROUND(
        order_item_discount * 100.0 /
        NULLIF(sales, 0),
        2
    ) AS discount_percentage

FROM dataco_orders

WHERE sales > 0

ORDER BY discount_percentage DESC
LIMIT 20;


-- 9.2 Compare Sales Before and After Discounts

SELECT
    category_name,

    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_discount), 2) AS total_discount,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(
        SUM(order_item_discount) * 100.0 /
        NULLIF(SUM(sales), 0),
        2
    ) AS discount_percentage

FROM dataco_orders

GROUP BY category_name

ORDER BY net_sales DESC;


-- ============================================================
-- 10. PROFIT ANALYSIS VALIDATION
-- ============================================================

-- IMPORTANT:
-- The profit columns have not yet been confirmed as
-- additive at the order-item level.
--
-- The following query checks how many distinct profit values
-- exist for each order. It helps investigate whether the
-- order-level profit is repeated across item records.


-- 10.1 Profit Values Per Order

SELECT
    order_id,

    COUNT(*) AS order_item_records,

    COUNT(DISTINCT order_profit_per_order)
        AS distinct_profit_values,

    ROUND(MAX(order_profit_per_order), 2)
        AS order_profit_value

FROM dataco_orders

GROUP BY order_id

HAVING COUNT(*) > 1

ORDER BY order_item_records DESC
LIMIT 20;


-- 10.2 Compare Profit Aggregation Methods

WITH order_profit AS
(
    SELECT
        order_id,

        MAX(order_profit_per_order) AS order_profit,

        COUNT(*) AS order_item_records

    FROM dataco_orders

    GROUP BY order_id
)

SELECT
    ROUND(SUM(order_profit), 2)
        AS profit_summed_once_per_order,

    ROUND(
        SUM(order_profit * order_item_records),
        2
    ) AS profit_summed_across_item_records,

    SUM(order_item_records) AS total_item_records

FROM order_profit;


-- ============================================================
-- 11. FINAL BUSINESS PERFORMANCE SUMMARY
-- ============================================================

WITH business_metrics AS
(
    SELECT
        COUNT(DISTINCT order_id) AS total_orders,

        COUNT(DISTINCT customer_id) AS total_customers,

        COUNT(DISTINCT product_card_id) AS total_products,

        SUM(order_item_quantity) AS total_quantity_sold,

        SUM(sales) AS gross_sales,

        SUM(order_item_discount) AS total_discount,

        SUM(order_item_total) AS net_sales

    FROM dataco_orders
)

SELECT
    total_orders,
    total_customers,
    total_products,
    total_quantity_sold,

    ROUND(gross_sales, 2) AS gross_sales,

    ROUND(total_discount, 2) AS total_discount,

    ROUND(net_sales, 2) AS net_sales,

    ROUND(
        net_sales / NULLIF(total_orders, 0),
        2
    ) AS average_order_value,

    ROUND(
        net_sales / NULLIF(total_customers, 0),
        2
    ) AS average_sales_per_customer

FROM business_metrics;


-- ============================================================
-- END OF FILE 08 - ADVANCED ANALYSIS
-- ============================================================