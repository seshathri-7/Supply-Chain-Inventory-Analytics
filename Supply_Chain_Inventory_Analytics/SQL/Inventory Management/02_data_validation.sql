
USE inventory_management;


-- 1. TOTAL RECORDS

SELECT
    COUNT(*) AS total_records
FROM inventory_data;


-- 2. DATASET DATE RANGE

SELECT
    MIN(date) AS first_date,
    MAX(date) AS last_date,
    DATEDIFF(MAX(date), MIN(date)) + 1 AS total_days
FROM inventory_data;


-- 3. UNIQUE ENTITY COUNTS

SELECT
    COUNT(DISTINCT sku_id) AS total_skus,
    COUNT(DISTINCT warehouse_id) AS total_warehouses,
    COUNT(DISTINCT supplier_id) AS total_suppliers,
    COUNT(DISTINCT region) AS total_regions
FROM inventory_data;


-- 4. MISSING VALUE CHECK

SELECT
    SUM(date IS NULL) AS missing_date,
    SUM(sku_id IS NULL) AS missing_sku,
    SUM(warehouse_id IS NULL) AS missing_warehouse,
    SUM(supplier_id IS NULL) AS missing_supplier,
    SUM(region IS NULL) AS missing_region,
    SUM(units_sold IS NULL) AS missing_units_sold,
    SUM(inventory_level IS NULL) AS missing_inventory_level,
    SUM(supplier_lead_time_days IS NULL) AS missing_lead_time,
    SUM(reorder_point IS NULL) AS missing_reorder_point,
    SUM(order_quantity IS NULL) AS missing_order_quantity,
    SUM(unit_cost IS NULL) AS missing_unit_cost,
    SUM(unit_price IS NULL) AS missing_unit_price,
    SUM(promotion_flag IS NULL) AS missing_promotion_flag,
    SUM(stockout_flag IS NULL) AS missing_stockout_flag,
    SUM(demand_forecast IS NULL) AS missing_demand_forecast,
    SUM(at_or_below_reorder_point IS NULL) AS missing_reorder_flag
FROM inventory_data;


-- 5. DUPLICATE RECORD CHECK

SELECT
    date,
    sku_id,
    warehouse_id,
    COUNT(*) AS duplicate_count
FROM inventory_data
GROUP BY
    date,
    sku_id,
    warehouse_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- 6. NEGATIVE VALUE CHECK

SELECT *
FROM inventory_data
WHERE
    units_sold < 0
    OR inventory_level < 0
    OR supplier_lead_time_days < 0
    OR reorder_point < 0
    OR order_quantity < 0
    OR unit_cost < 0
    OR unit_price < 0
    OR demand_forecast < 0;


-- 7. INVALID FLAG CHECK

SELECT *
FROM inventory_data
WHERE
    promotion_flag NOT IN (0, 1)
    OR stockout_flag NOT IN (0, 1)
    OR at_or_below_reorder_point NOT IN (0, 1);


-- 8. REORDER POINT FLAG VALIDATION

SELECT
    COUNT(*) AS total_records,

    SUM(
        at_or_below_reorder_point <>
        CASE
            WHEN inventory_level <= reorder_point THEN 1
            ELSE 0
        END
    ) AS inconsistent_records

FROM inventory_data;


-- 9. STOCKOUT FLAG DISTRIBUTION

SELECT
    stockout_flag,
    COUNT(*) AS total_records,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM inventory_data),
        2
    ) AS percentage

FROM inventory_data
GROUP BY stockout_flag;


-- 10. PROMOTION FLAG DISTRIBUTION

SELECT
    promotion_flag,
    COUNT(*) AS total_records,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM inventory_data),
        2
    ) AS percentage

FROM inventory_data
GROUP BY promotion_flag;


-- 11. ZERO VALUE CHECK

SELECT
    SUM(units_sold = 0) AS zero_units_sold,
    SUM(inventory_level = 0) AS zero_inventory,
    SUM(supplier_lead_time_days = 0) AS zero_lead_time,
    SUM(reorder_point = 0) AS zero_reorder_point,
    SUM(order_quantity = 0) AS zero_order_quantity,
    SUM(unit_cost = 0) AS zero_unit_cost,
    SUM(unit_price = 0) AS zero_unit_price,
    SUM(demand_forecast = 0) AS zero_demand_forecast
FROM inventory_data;


-- 12. LOGICAL VALIDATION CHECK

SELECT *
FROM inventory_data
WHERE
    inventory_level < reorder_point
    AND at_or_below_reorder_point = 0;