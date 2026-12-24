use supply_chain_analytics;


-- ============================================================
-- 1. OVERALL SHIPPING PERFORMANCE
-- ============================================================

-- 1.1 Overall Shipping Metrics

SELECT
    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(AVG(days_for_shipping_real), 2)
        AS average_actual_shipping_days,

    ROUND(AVG(days_for_shipment_scheduled), 2)
        AS average_scheduled_shipping_days,

    SUM(
        CASE
            WHEN days_for_shipping_real >
                 days_for_shipment_scheduled
            THEN 1
            ELSE 0
        END
    ) AS delayed_order_records,

    SUM(
        CASE
            WHEN days_for_shipping_real <=
                 days_for_shipment_scheduled
            THEN 1
            ELSE 0
        END
    ) AS on_time_order_records

FROM
(
    SELECT DISTINCT
        order_id,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
) AS order_shipping;


-- 1.2 Shipping Delay in Days

SELECT
    ROUND(
        AVG(
            days_for_shipping_real -
            days_for_shipment_scheduled
        ),
        2
    ) AS average_shipping_delay_days,

    MAX(
        days_for_shipping_real -
        days_for_shipment_scheduled
    ) AS maximum_shipping_delay_days,

    MIN(
        days_for_shipping_real -
        days_for_shipment_scheduled
    ) AS minimum_shipping_delay_days

FROM
(
    SELECT DISTINCT
        order_id,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
) AS order_shipping;


-- ============================================================
-- 2. DELIVERY STATUS ANALYSIS
-- ============================================================

-- 2.1 Orders by Delivery Status

SELECT
    delivery_status,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(
        COUNT(DISTINCT order_id) * 100.0 /
        (SELECT COUNT(DISTINCT order_id)
         FROM dataco_orders),
        2
    ) AS order_percentage

FROM dataco_orders
GROUP BY delivery_status
ORDER BY total_orders DESC;


-- 2.2 Sales by Delivery Status

SELECT
    delivery_status,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    SUM(order_item_quantity) AS total_quantity_sold

FROM dataco_orders
GROUP BY delivery_status
ORDER BY total_net_sales DESC;


-- 2.3 Late Delivery Risk Analysis

SELECT
    late_delivery_risk,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY late_delivery_risk
ORDER BY late_delivery_risk;


-- 2.4 Late Delivery Risk Percentage

SELECT
    COUNT(DISTINCT CASE
        WHEN late_delivery_risk = 1 THEN order_id
    END) AS high_risk_orders,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN late_delivery_risk = 1 THEN order_id
        END) * 100.0 /
        COUNT(DISTINCT order_id),
        2
    ) AS late_delivery_risk_percentage

FROM dataco_orders;


-- ============================================================
-- 3. SHIPPING MODE ANALYSIS
-- ============================================================

-- 3.1 Orders by Shipping Mode

SELECT
    shipping_mode,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(
        AVG(days_for_shipping_real),
        2
    ) AS average_actual_shipping_days,

    ROUND(
        AVG(days_for_shipment_scheduled),
        2
    ) AS average_scheduled_shipping_days

FROM
(
    SELECT DISTINCT
        order_id,
        shipping_mode,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
) AS order_shipping

GROUP BY shipping_mode
ORDER BY total_orders DESC;


-- 3.2 Shipping Mode Delivery Performance

SELECT
    shipping_mode,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(DISTINCT CASE
        WHEN days_for_shipping_real >
             days_for_shipment_scheduled
        THEN order_id
    END) AS delayed_orders,

    COUNT(DISTINCT CASE
        WHEN days_for_shipping_real <=
             days_for_shipment_scheduled
        THEN order_id
    END) AS on_time_orders,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN days_for_shipping_real >
                 days_for_shipment_scheduled
            THEN order_id
        END) * 100.0 /
        COUNT(DISTINCT order_id),
        2
    ) AS delayed_order_percentage

FROM
(
    SELECT DISTINCT
        order_id,
        shipping_mode,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
) AS order_shipping

GROUP BY shipping_mode
ORDER BY delayed_order_percentage DESC;


-- 3.3 Average Shipping Delay by Shipping Mode

SELECT
    shipping_mode,

    ROUND(
        AVG(
            days_for_shipping_real -
            days_for_shipment_scheduled
        ),
        2
    ) AS average_shipping_delay_days,

    MAX(
        days_for_shipping_real -
        days_for_shipment_scheduled
    ) AS maximum_shipping_delay_days

FROM
(
    SELECT DISTINCT
        order_id,
        shipping_mode,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
) AS order_shipping

GROUP BY shipping_mode
ORDER BY average_shipping_delay_days DESC;


-- ============================================================
-- 4. SHIPPING DELAY ANALYSIS
-- ============================================================

-- 4.1 Orders by Shipping Delay Category

WITH order_shipping AS
(
    SELECT DISTINCT
        order_id,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
)

SELECT
    CASE
        WHEN days_for_shipping_real <
             days_for_shipment_scheduled
        THEN 'Early Delivery'

        WHEN days_for_shipping_real =
             days_for_shipment_scheduled
        THEN 'On-Time Delivery'

        ELSE 'Late Delivery'
    END AS shipping_performance,

    COUNT(*) AS total_orders

FROM order_shipping
GROUP BY shipping_performance
ORDER BY total_orders DESC;


-- 4.2 Orders by Number of Delay Days

WITH order_shipping AS
(
    SELECT DISTINCT
        order_id,

        days_for_shipping_real -
        days_for_shipment_scheduled AS delay_days

    FROM dataco_orders
)

SELECT
    delay_days,

    COUNT(*) AS total_orders

FROM order_shipping
WHERE delay_days > 0
GROUP BY delay_days
ORDER BY delay_days;


-- 4.3 Orders Delayed by More Than 2 Days

WITH order_shipping AS
(
    SELECT DISTINCT
        order_id,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
)

SELECT
    COUNT(*) AS delayed_orders,

    ROUND(
        AVG(
            days_for_shipping_real -
            days_for_shipment_scheduled
        ),
        2
    ) AS average_delay_days

FROM order_shipping
WHERE days_for_shipping_real >
      days_for_shipment_scheduled + 2;


-- ============================================================
-- 5. MONTHLY SHIPPING PERFORMANCE
-- ============================================================

-- 5.1 Monthly Delivery Performance

WITH order_shipping AS
(
    SELECT DISTINCT
        order_id,
        order_date_dateorders,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
)

SELECT
    DATE_FORMAT(order_date_dateorders, '%Y-%m')
        AS order_month,

    COUNT(*) AS total_orders,

    COUNT(CASE
        WHEN days_for_shipping_real >
             days_for_shipment_scheduled
        THEN 1
    END) AS delayed_orders,

    ROUND(
        AVG(days_for_shipping_real),
        2
    ) AS average_actual_shipping_days,

    ROUND(
        AVG(days_for_shipment_scheduled),
        2
    ) AS average_scheduled_shipping_days

FROM order_shipping
GROUP BY DATE_FORMAT(order_date_dateorders, '%Y-%m')
ORDER BY order_month;


-- 5.2 Monthly Late Delivery Percentage

WITH order_shipping AS
(
    SELECT DISTINCT
        order_id,
        order_date_dateorders,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
)

SELECT
    DATE_FORMAT(order_date_dateorders, '%Y-%m')
        AS order_month,

    COUNT(*) AS total_orders,

    COUNT(CASE
        WHEN days_for_shipping_real >
             days_for_shipment_scheduled
        THEN 1
    END) AS delayed_orders,

    ROUND(
        COUNT(CASE
            WHEN days_for_shipping_real >
                 days_for_shipment_scheduled
            THEN 1
        END) * 100.0 /
        COUNT(*),
        2
    ) AS delayed_order_percentage

FROM order_shipping
GROUP BY DATE_FORMAT(order_date_dateorders, '%Y-%m')
ORDER BY order_month;


-- ============================================================
-- 6. GEOGRAPHICAL SHIPPING ANALYSIS
-- ============================================================

-- 6.1 Delivery Performance by Order Country

WITH order_shipping AS
(
    SELECT DISTINCT
        order_id,
        order_country,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
)

SELECT
    order_country,

    COUNT(*) AS total_orders,

    COUNT(CASE
        WHEN days_for_shipping_real >
             days_for_shipment_scheduled
        THEN 1
    END) AS delayed_orders,

    ROUND(
        AVG(days_for_shipping_real),
        2
    ) AS average_shipping_days

FROM order_shipping
GROUP BY order_country
ORDER BY delayed_orders DESC
LIMIT 20;


-- 6.2 Delivery Performance by Order Region

WITH order_shipping AS
(
    SELECT DISTINCT
        order_id,
        order_region,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
)

SELECT
    order_region,

    COUNT(*) AS total_orders,

    COUNT(CASE
        WHEN days_for_shipping_real >
             days_for_shipment_scheduled
        THEN 1
    END) AS delayed_orders,

    ROUND(
        COUNT(CASE
            WHEN days_for_shipping_real >
                 days_for_shipment_scheduled
            THEN 1
        END) * 100.0 /
        COUNT(*),
        2
    ) AS delayed_order_percentage

FROM order_shipping
GROUP BY order_region
ORDER BY delayed_order_percentage DESC;


-- 6.3 Delivery Performance by Order State

WITH order_shipping AS
(
    SELECT DISTINCT
        order_id,
        order_state,
        order_country,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
)

SELECT
    order_state,
    order_country,

    COUNT(*) AS total_orders,

    COUNT(CASE
        WHEN days_for_shipping_real >
             days_for_shipment_scheduled
        THEN 1
    END) AS delayed_orders,

    ROUND(
        AVG(days_for_shipping_real),
        2
    ) AS average_shipping_days

FROM order_shipping
GROUP BY
    order_state,
    order_country

ORDER BY delayed_orders DESC
LIMIT 20;


-- ============================================================
-- 7. SHIPPING DATE ANALYSIS
-- ============================================================

-- 7.1 Monthly Shipment Volume

WITH order_shipping AS
(
    SELECT DISTINCT
        order_id,
        shipping_date_dateorders
    FROM dataco_orders
)

SELECT
    DATE_FORMAT(shipping_date_dateorders, '%Y-%m')
        AS shipping_month,

    COUNT(*) AS total_shipments

FROM order_shipping
GROUP BY DATE_FORMAT(shipping_date_dateorders, '%Y-%m')
ORDER BY shipping_month;


-- 7.2 Orders with Missing Shipping Dates

SELECT
    COUNT(DISTINCT order_id) AS orders_with_missing_shipping_date

FROM dataco_orders
WHERE shipping_date_dateorders IS NULL;


-- 7.3 Orders with Shipping Date Before Order Date

SELECT
    COUNT(DISTINCT order_id) AS invalid_shipping_date_orders

FROM dataco_orders
WHERE shipping_date_dateorders <
      order_date_dateorders;


-- ============================================================
-- 8. SHIPPING AND SALES ANALYSIS
-- ============================================================

-- 8.1 Sales by Shipping Mode

SELECT
    shipping_mode,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales,

    SUM(order_item_quantity) AS total_quantity_sold,

    ROUND(
        SUM(order_item_total) /
        COUNT(DISTINCT order_id),
        2
    ) AS average_order_value

FROM dataco_orders
GROUP BY shipping_mode
ORDER BY total_net_sales DESC;


-- 8.2 Sales Impact of Late Deliveries

SELECT
    CASE
        WHEN days_for_shipping_real >
             days_for_shipment_scheduled
        THEN 'Late Delivery'
        ELSE 'On-Time or Early Delivery'
    END AS delivery_performance,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(order_item_total), 2) AS total_net_sales

FROM dataco_orders
GROUP BY delivery_performance
ORDER BY total_orders DESC;


-- ============================================================
-- 9. SHIPPING ANALYSIS SUMMARY
-- ============================================================

WITH order_shipping AS
(
    SELECT DISTINCT
        order_id,
        days_for_shipping_real,
        days_for_shipment_scheduled
    FROM dataco_orders
)

SELECT
    COUNT(*) AS total_orders,

    COUNT(CASE
        WHEN days_for_shipping_real >
             days_for_shipment_scheduled
        THEN 1
    END) AS delayed_orders,

    COUNT(CASE
        WHEN days_for_shipping_real <=
             days_for_shipment_scheduled
        THEN 1
    END) AS on_time_or_early_orders,

    ROUND(
        COUNT(CASE
            WHEN days_for_shipping_real >
                 days_for_shipment_scheduled
            THEN 1
        END) * 100.0 /
        COUNT(*),
        2
    ) AS delayed_order_percentage,

    ROUND(
        AVG(days_for_shipping_real),
        2
    ) AS average_actual_shipping_days,

    ROUND(
        AVG(days_for_shipment_scheduled),
        2
    ) AS average_scheduled_shipping_days

FROM order_shipping;
