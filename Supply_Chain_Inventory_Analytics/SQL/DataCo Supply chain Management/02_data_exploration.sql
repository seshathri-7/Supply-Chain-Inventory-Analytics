/* EXPLORE TOTAL NUMBER OF ORDERS */

SELECT
    COUNT(DISTINCT order_id) AS total_orders
FROM dataco_orders;


/* EXPLORE ORDER ITEM QUANTITY */

SELECT
    MIN(order_item_quantity) AS minimum_quantity,
    MAX(order_item_quantity) AS maximum_quantity,
    ROUND(AVG(order_item_quantity), 2) AS average_quantity,
    SUM(order_item_quantity) AS total_quantity_sold
FROM dataco_orders;


/* EXPLORE SALES PERFORMANCE */

SELECT
    MIN(sales) AS minimum_sales,
    MAX(sales) AS maximum_sales,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(SUM(sales), 2) AS total_sales
FROM dataco_orders;


/* EXPLORE ORDER ITEM PROFIT */

SELECT
    MIN(order_item_profit_ratio) AS minimum_profit_ratio,
    MAX(order_item_profit_ratio) AS maximum_profit_ratio,
    ROUND(AVG(order_item_profit_ratio), 4) AS average_profit_ratio
FROM dataco_orders;


/* EXPLORE ORDER ITEM TOTAL */

SELECT
    MIN(order_item_total) AS minimum_order_item_total,
    MAX(order_item_total) AS maximum_order_item_total,
    ROUND(AVG(order_item_total), 2) AS average_order_item_total,
    ROUND(SUM(order_item_total), 2) AS total_order_item_value
FROM dataco_orders;


/* EXPLORE CUSTOMER INFORMATION */

SELECT
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT customer_segment) AS total_customer_segments
FROM dataco_orders;


/* EXPLORE PRODUCT INFORMATION */

SELECT
    COUNT(DISTINCT product_id) AS total_products,
    COUNT(DISTINCT product_name) AS total_product_names,
    COUNT(DISTINCT category_name) AS total_categories,
    COUNT(DISTINCT department_name) AS total_departments
FROM dataco_orders;


/* EXPLORE ORDER DATE RANGE */

SELECT
    MIN(order_date_dateorders) AS earliest_order_date,
    MAX(order_date_dateorders) AS latest_order_date,
    COUNT(DISTINCT DATE(order_date_dateorders)) AS total_order_dates
FROM dataco_orders;


/* EXPLORE SHIPPING MODES */

SELECT
    COUNT(DISTINCT shipping_mode) AS total_shipping_modes
FROM dataco_orders;


/* EXPLORE DELIVERY STATUS */

SELECT
    COUNT(DISTINCT delivery_status) AS total_delivery_statuses
FROM dataco_orders;
