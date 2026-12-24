use supply_chain_analytics;

/* CHECK TOTAL NUMBER OF RECORDS */

SELECT
    COUNT(*) AS total_records
FROM dataco_orders;


/* CHECK MISSING ORDER IDS */

SELECT
    COUNT(*) AS missing_order_ids
FROM dataco_orders
WHERE order_id IS NULL
   OR TRIM(order_id) = '';


/* CHECK MISSING CUSTOMER IDS */

SELECT
    COUNT(*) AS missing_customer_ids
FROM dataco_orders
WHERE customer_id IS NULL;


/* CHECK MISSING PRODUCT IDS */

SELECT
    COUNT(*) AS missing_product_ids
FROM dataco_orders
WHERE product_id IS NULL;


/* CHECK MISSING SALES VALUES */

SELECT
    COUNT(*) AS missing_sales
FROM dataco_orders
WHERE sales IS NULL;


/* CHECK DUPLICATE ORDER ITEM IDS */

SELECT
    order_item_id,
    COUNT(*) AS duplicate_count
FROM dataco_orders
GROUP BY order_item_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


/* CHECK ORDERS WITH MULTIPLE RECORDS */

SELECT
    order_id,
    COUNT(*) AS record_count
FROM dataco_orders
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY record_count DESC;


/* CHECK ORDERS WITH MULTIPLE RECORDS */

SELECT
    order_id,
    COUNT(*) AS record_count
FROM dataco_orders
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY record_count DESC;


/* CHECK ZERO OR NEGATIVE ORDER QUANTITIES */

SELECT
    COUNT(*) AS invalid_quantity_records
FROM dataco_orders
WHERE order_item_quantity <= 0;


/* CHECK NEGATIVE SALES VALUES */

SELECT
    COUNT(*) AS negative_sales_records
FROM dataco_orders
WHERE sales < 0;


/* CHECK NEGATIVE SALES VALUES */

SELECT
    COUNT(*) AS negative_sales_records
FROM dataco_orders
WHERE sales < 0;

/* CHECK ZERO SALES VALUES */

SELECT
    COUNT(*) AS zero_sales_records
FROM dataco_orders
WHERE sales = 0;


/* CHECK NEGATIVE PROFIT RATIOS */

SELECT
    COUNT(*) AS negative_profit_records
FROM dataco_orders
WHERE order_item_profit_ratio < 0;


/* CHECK MISSING DELIVERY STATUS */

SELECT
    COUNT(*) AS missing_delivery_status
FROM dataco_orders
WHERE delivery_status IS NULL
   OR TRIM(delivery_status) = '';


/* CHECK MISSING SHIPPING MODE */

SELECT
    COUNT(*) AS missing_shipping_mode
FROM dataco_orders
WHERE shipping_mode IS NULL
   OR TRIM(shipping_mode) = '';


/* CHECK INVALID SHIPPING DAYS */

SELECT
    COUNT(*) AS invalid_shipping_days
FROM dataco_orders
WHERE days_for_shipping_real < 0
   OR days_for_shipment_scheduled < 0;


/* CHECK DUPLICATE COMPLETE RECORDS */

SELECT
    COUNT(*) AS duplicate_record_groups
FROM (
    SELECT
        order_id,
        order_item_id,
        product_id,
        customer_id,
        COUNT(*) AS record_count
    FROM dataco_orders
    GROUP BY
        order_id,
        order_item_id,
        product_id,
        customer_id
    HAVING COUNT(*) > 1
) AS duplicates;