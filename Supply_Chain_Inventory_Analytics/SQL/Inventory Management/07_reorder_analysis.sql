USE inventory_management;

-- 1. OVERALL REORDER SUMMARY
-- Understand the overall reorder situation.

SELECT
    COUNT(*) AS total_records,
    SUM(at_or_below_reorder_point) AS reorder_records,
    COUNT(*) - SUM(at_or_below_reorder_point) AS normal_records,
    ROUND(
        SUM(at_or_below_reorder_point) * 100.0 / COUNT(*),
        2
    ) AS reorder_percentage
FROM inventory_data;


-- 2. REORDER ANALYSIS BY SKU
-- Identify SKUs with the highest reorder frequency.

SELECT
    sku_id,
    COUNT(*) AS total_records,
    SUM(at_or_below_reorder_point) AS reorder_records,
    ROUND(
        SUM(at_or_below_reorder_point) * 100.0 / COUNT(*),
        2
    ) AS reorder_percentage,
    ROUND(AVG(inventory_level), 2) AS avg_inventory_level,
    ROUND(AVG(reorder_point), 2) AS avg_reorder_point
FROM inventory_data
GROUP BY sku_id
ORDER BY reorder_percentage DESC;


-- 3. TOP 10 SKUs WITH HIGHEST REORDER FREQUENCY
-- Identify products that frequently reach the reorder point.

SELECT
    sku_id,
    SUM(at_or_below_reorder_point) AS reorder_records,
    ROUND(
        SUM(at_or_below_reorder_point) * 100.0 / COUNT(*),
        2
    ) AS reorder_percentage
FROM inventory_data
GROUP BY sku_id
ORDER BY reorder_records DESC
LIMIT 10;


-- 4. TOP 10 SKUs WITH LOWEST REORDER FREQUENCY
-- Identify products that rarely reach the reorder point.

SELECT
    sku_id,
    SUM(at_or_below_reorder_point) AS reorder_records,
    ROUND(
        SUM(at_or_below_reorder_point) * 100.0 / COUNT(*),
        2
    ) AS reorder_percentage
FROM inventory_data
GROUP BY sku_id
ORDER BY reorder_records ASC
LIMIT 10;


-- 5. REORDER ANALYSIS BY WAREHOUSE
-- Compare reorder requirements across warehouses.

SELECT
    warehouse_id,
    COUNT(*) AS total_records,
    SUM(at_or_below_reorder_point) AS reorder_records,
    ROUND(
        SUM(at_or_below_reorder_point) * 100.0 / COUNT(*),
        2
    ) AS reorder_percentage,
    ROUND(AVG(inventory_level), 2) AS avg_inventory_level,
    ROUND(AVG(reorder_point), 2) AS avg_reorder_point
FROM inventory_data
GROUP BY warehouse_id
ORDER BY reorder_percentage DESC;


-- 6. REORDER ANALYSIS BY REGION
-- Identify regions with higher reorder activity.

SELECT
    region,
    COUNT(*) AS total_records,
    SUM(at_or_below_reorder_point) AS reorder_records,
    ROUND(
        SUM(at_or_below_reorder_point) * 100.0 / COUNT(*),
        2
    ) AS reorder_percentage,
    ROUND(AVG(inventory_level), 2) AS avg_inventory_level
FROM inventory_data
GROUP BY region
ORDER BY reorder_percentage DESC;


-- 7. REORDER ANALYSIS BY SUPPLIER
-- Compare reorder activity associated with suppliers.

SELECT
    supplier_id,
    COUNT(*) AS total_records,
    SUM(at_or_below_reorder_point) AS reorder_records,
    ROUND(
        SUM(at_or_below_reorder_point) * 100.0 / COUNT(*),
        2
    ) AS reorder_percentage,
    ROUND(AVG(supplier_lead_time_days), 2) AS avg_lead_time_days
FROM inventory_data
GROUP BY supplier_id
ORDER BY reorder_percentage DESC;


-- 8. INVENTORY LEVEL VS REORDER POINT
-- Calculate the difference between inventory and reorder point.

SELECT
    sku_id,
    warehouse_id,
    ROUND(AVG(inventory_level), 2) AS avg_inventory_level,
    ROUND(AVG(reorder_point), 2) AS avg_reorder_point,
    ROUND(
        AVG(inventory_level - reorder_point),
        2
    ) AS avg_inventory_difference,
    SUM(at_or_below_reorder_point) AS reorder_records
FROM inventory_data
GROUP BY sku_id, warehouse_id
ORDER BY avg_inventory_difference ASC
LIMIT 20;


-- 9. DAILY REORDER TREND
-- Understand how reorder activity changes over time.

SELECT
    date,
    COUNT(*) AS total_records,
    SUM(at_or_below_reorder_point) AS reorder_records,
    ROUND(
        SUM(at_or_below_reorder_point) * 100.0 / COUNT(*),
        2
    ) AS reorder_percentage
FROM inventory_data
GROUP BY date
ORDER BY date;


-- 10. MONTHLY REORDER TREND
-- Compare reorder activity month by month.

SELECT
    YEAR(date) AS year_number,
    MONTH(date) AS month_number,
    MONTHNAME(date) AS month_name,
    COUNT(*) AS total_records,
    SUM(at_or_below_reorder_point) AS reorder_records,
    ROUND(
        SUM(at_or_below_reorder_point) * 100.0 / COUNT(*),
        2
    ) AS reorder_percentage
FROM inventory_data
GROUP BY
    YEAR(date),
    MONTH(date),
    MONTHNAME(date)
ORDER BY year_number, month_number;


-- 11. REORDER QUANTITY ANALYSIS
-- Examine order quantities for records that reached the reorder point.

SELECT
    sku_id,
    COUNT(*) AS reorder_records,
    ROUND(AVG(order_quantity), 2) AS avg_order_quantity,
    MIN(order_quantity) AS min_order_quantity,
    MAX(order_quantity) AS max_order_quantity,
    SUM(order_quantity) AS total_order_quantity
FROM inventory_data
WHERE at_or_below_reorder_point = 1
GROUP BY sku_id
ORDER BY total_order_quantity DESC
LIMIT 20;


-- 12. REORDER PRIORITY ANALYSIS
-- Classify inventory records based on their inventory level
-- compared with their reorder point.

SELECT
    sku_id,
    warehouse_id,
    ROUND(AVG(inventory_level), 2) AS avg_inventory_level,
    ROUND(AVG(reorder_point), 2) AS avg_reorder_point,

    CASE
        WHEN AVG(inventory_level) < AVG(reorder_point)
            THEN 'Below Reorder Point'

        WHEN AVG(inventory_level) = AVG(reorder_point)
            THEN 'At Reorder Point'

        ELSE 'Above Reorder Point'
    END AS reorder_status,

    SUM(at_or_below_reorder_point) AS reorder_records

FROM inventory_data
GROUP BY sku_id, warehouse_id
ORDER BY
    reorder_records DESC,
    avg_inventory_level ASC;
