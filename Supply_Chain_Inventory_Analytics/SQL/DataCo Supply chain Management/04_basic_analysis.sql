USE supply_chain_analytics;

-- ============================================================
-- 1. OVERALL DATASET SUMMARY
-- ============================================================

-- 1.1 Total number of order-item records

SELECT
    COUNT(*) AS total_order_item_records
FROM dataco_orders;


-- 1.2 Total number of distinct orders

SELECT
    COUNT(DISTINCT order_id) AS total_orders
FROM dataco_orders;


-- 1.3 Total number of distinct customers

SELECT
    COUNT(DISTINCT customer_id) AS total_customers
FROM dataco_orders;


-- 1.4 Total number of distinct products

SELECT
    COUNT(DISTINCT product_card_id) AS total_products
FROM dataco_orders;


-- 1.5 Total quantity sold

SELECT
    SUM(order_item_quantity) AS total_quantity_sold
FROM dataco_orders;


-- 1.6 Overall business performance

SELECT
    COUNT(*) AS total_order_item_records,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(DISTINCT customer_id) AS total_customers,

    COUNT(DISTINCT product_card_id) AS total_products,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_item_discount), 2) AS total_discount,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders;


-- ============================================================
-- 2. SALES AND PROFIT SUMMARY
-- ============================================================

-- 2.1 Gross sales, net sales and total discount

SELECT
    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_item_discount), 2) AS total_discount

FROM dataco_orders;


-- 2.2 Total profit and profit margin

SELECT
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,

    ROUND(
        SUM(order_profit_per_order) /
        NULLIF(SUM(order_item_total), 0) * 100,
        2
    ) AS profit_margin_percentage

FROM dataco_orders;


-- 2.3 Average gross sales per order-item record

SELECT
    ROUND(AVG(sales), 2) AS average_gross_sales_per_record
FROM dataco_orders;


-- 2.4 Average net sales per order-item record

SELECT
    ROUND(AVG(order_item_total), 2) AS average_net_sales_per_record
FROM dataco_orders;


-- 2.5 Average Order Value (AOV)

SELECT
    ROUND(
        SUM(order_item_total) /
        NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS average_order_value

FROM dataco_orders;


-- 2.6 Average profit per order

SELECT
    ROUND(
        SUM(order_profit_per_order) /
        NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS average_profit_per_order

FROM dataco_orders;


-- ============================================================
-- 3. ORDER STATUS ANALYSIS
-- ============================================================

-- 3.1 Number of orders by order status

SELECT
    order_status,

    COUNT(DISTINCT order_id) AS total_orders

FROM dataco_orders

GROUP BY order_status

ORDER BY total_orders DESC;


-- 3.2 Sales by order status

SELECT
    order_status,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY order_status

ORDER BY net_sales DESC;


-- ============================================================
-- 4. DELIVERY STATUS ANALYSIS
-- ============================================================

-- 4.1 Number of records by delivery status

SELECT
    delivery_status,

    COUNT(*) AS total_order_item_records

FROM dataco_orders

GROUP BY delivery_status

ORDER BY total_order_item_records DESC;


-- 4.2 Orders by delivery status

SELECT
    delivery_status,

    COUNT(DISTINCT order_id) AS total_orders

FROM dataco_orders

GROUP BY delivery_status

ORDER BY total_orders DESC;


-- 4.3 Sales and profit by delivery status

SELECT
    delivery_status,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY delivery_status

ORDER BY net_sales DESC;


-- ============================================================
-- 5. SHIPPING MODE ANALYSIS
-- ============================================================

-- 5.1 Order distribution by shipping mode

SELECT
    shipping_mode,

    COUNT(DISTINCT order_id) AS total_orders

FROM dataco_orders

GROUP BY shipping_mode

ORDER BY total_orders DESC;


-- 5.2 Sales by shipping mode

SELECT
    shipping_mode,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY shipping_mode

ORDER BY net_sales DESC;


-- ============================================================
-- 6. CUSTOMER SEGMENT ANALYSIS
-- ============================================================

-- 6.1 Customer distribution by segment

SELECT
    customer_segment,

    COUNT(DISTINCT customer_id) AS total_customers

FROM dataco_orders

GROUP BY customer_segment

ORDER BY total_customers DESC;


-- 6.2 Sales and profit by customer segment

SELECT
    customer_segment,

    COUNT(DISTINCT customer_id) AS total_customers,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY customer_segment

ORDER BY net_sales DESC;


-- ============================================================
-- 7. MARKET ANALYSIS
-- ============================================================

-- 7.1 Order distribution by market

SELECT
    market,

    COUNT(DISTINCT order_id) AS total_orders

FROM dataco_orders

GROUP BY market

ORDER BY total_orders DESC;


-- 7.2 Sales and profit by market

SELECT
    market,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY market

ORDER BY net_sales DESC;


-- ============================================================
-- 8. REGIONAL ANALYSIS
-- ============================================================

-- 8.1 Orders by order region

SELECT
    order_region,

    COUNT(DISTINCT order_id) AS total_orders

FROM dataco_orders

GROUP BY order_region

ORDER BY total_orders DESC;


-- 8.2 Sales by order region

SELECT
    order_region,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY order_region

ORDER BY net_sales DESC;


-- ============================================================
-- 9. COUNTRY ANALYSIS
-- ============================================================

-- 9.1 Orders by country

SELECT
    order_country,

    COUNT(DISTINCT order_id) AS total_orders

FROM dataco_orders

GROUP BY order_country

ORDER BY total_orders DESC;


-- 9.2 Sales and profit by country

SELECT
    order_country,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY order_country

ORDER BY net_sales DESC;


-- ============================================================
-- 10. PRODUCT CATEGORY OVERVIEW
-- ============================================================

-- 10.1 Orders by product category

SELECT
    category_name,

    COUNT(DISTINCT order_id) AS total_orders,

    SUM(order_item_quantity) AS total_quantity_sold

FROM dataco_orders

GROUP BY category_name

ORDER BY total_quantity_sold DESC;


-- 10.2 Sales and profit by product category

SELECT
    category_name,

    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY category_name

ORDER BY net_sales DESC;


-- ============================================================
-- 11. DEPARTMENT ANALYSIS
-- ============================================================

-- 11.1 Orders and quantity by department

SELECT
    department_name,

    COUNT(DISTINCT order_id) AS total_orders,

    SUM(order_item_quantity) AS total_quantity_sold

FROM dataco_orders

GROUP BY department_name

ORDER BY total_quantity_sold DESC;


-- 11.2 Sales and profit by department

SELECT
    department_name,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY department_name

ORDER BY net_sales DESC;


-- ============================================================
-- 12. MONTHLY SALES ANALYSIS
-- ============================================================

-- 12.1 Monthly order distribution

SELECT
    YEAR(order_date_dateorders) AS order_year,

    MONTH(order_date_dateorders) AS order_month,

    COUNT(DISTINCT order_id) AS total_orders

FROM dataco_orders

GROUP BY
    YEAR(order_date_dateorders),
    MONTH(order_date_dateorders)

ORDER BY
    order_year,
    order_month;


-- 12.2 Monthly sales and profit

SELECT
    YEAR(order_date_dateorders) AS order_year,

    MONTH(order_date_dateorders) AS order_month,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit

FROM dataco_orders

GROUP BY
    YEAR(order_date_dateorders),
    MONTH(order_date_dateorders)

ORDER BY
    order_year,
    order_month;


-- ============================================================
-- 13. YEARLY BUSINESS PERFORMANCE
-- ============================================================

-- 13.1 Yearly sales, orders and profit

SELECT
    YEAR(order_date_dateorders) AS order_year,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(DISTINCT customer_id) AS total_customers,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_profit_per_order), 2) AS total_profit,

    SUM(order_item_quantity) AS total_quantity_sold

FROM dataco_orders

GROUP BY YEAR(order_date_dateorders)

ORDER BY order_year;


-- ============================================================
-- 14. CUSTOMER LOCATION ANALYSIS
-- ============================================================

-- 14.1 Customer distribution by country

SELECT
    customer_country,

    COUNT(DISTINCT customer_id) AS total_customers

FROM dataco_orders

GROUP BY customer_country

ORDER BY total_customers DESC;


-- 14.2 Customer distribution by city

SELECT
    customer_city,

    customer_country,

    COUNT(DISTINCT customer_id) AS total_customers

FROM dataco_orders

GROUP BY
    customer_city,
    customer_country

ORDER BY total_customers DESC

LIMIT 20;


-- ============================================================
-- 15. FINAL BUSINESS PERFORMANCE SUMMARY
-- ============================================================

SELECT
    COUNT(*) AS total_order_item_records,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(DISTINCT customer_id) AS total_customers,

    COUNT(DISTINCT product_card_id) AS total_products,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(SUM(sales), 2) AS gross_sales,

    ROUND(SUM(order_item_total), 2) AS net_sales,

    ROUND(SUM(order_item_discount), 2) AS total_discount,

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



