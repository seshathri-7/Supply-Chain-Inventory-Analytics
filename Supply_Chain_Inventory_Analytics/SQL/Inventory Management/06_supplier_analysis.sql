Use inventory_management;

-- 1. OVERALL SUPPLIER PERFORMANCE
-- Understand the overall performance of each supplier.

SELECT
    supplier_id,
    COUNT(*) AS total_records,
    COUNT(DISTINCT sku_id) AS total_skus,
    COUNT(DISTINCT warehouse_id) AS total_warehouses,
    ROUND(AVG(supplier_lead_time_days), 2) AS avg_lead_time_days,
    SUM(units_sold) AS total_units_sold,
    ROUND(AVG(unit_cost), 2) AS avg_unit_cost,
    ROUND(AVG(inventory_level), 2) AS avg_inventory_level
FROM inventory_data
GROUP BY supplier_id
ORDER BY total_units_sold DESC;


-- 2. SUPPLIER LEAD TIME ANALYSIS
-- Compare average, minimum, and maximum delivery lead times.

SELECT
    supplier_id,
    ROUND(AVG(supplier_lead_time_days), 2) AS avg_lead_time_days,
    MIN(supplier_lead_time_days) AS min_lead_time_days,
    MAX(supplier_lead_time_days) AS max_lead_time_days
FROM inventory_data
GROUP BY supplier_id
ORDER BY avg_lead_time_days ASC;


-- 3. SUPPLIERS WITH THE HIGHEST LEAD TIME
-- Identify suppliers that take longer to deliver.

SELECT
    supplier_id,
    ROUND(AVG(supplier_lead_time_days), 2) AS avg_lead_time_days
FROM inventory_data
GROUP BY supplier_id
ORDER BY avg_lead_time_days DESC
LIMIT 5;


-- 4. SUPPLIERS WITH THE LOWEST LEAD TIME
-- Identify suppliers with shorter delivery lead times.

SELECT
    supplier_id,
    ROUND(AVG(supplier_lead_time_days), 2) AS avg_lead_time_days
FROM inventory_data
GROUP BY supplier_id
ORDER BY avg_lead_time_days ASC
LIMIT 5;


-- 5. SUPPLIER INVENTORY ANALYSIS
-- Compare inventory levels associated with each supplier.

SELECT
    supplier_id,
    ROUND(AVG(inventory_level), 2) AS avg_inventory_level,
    MIN(inventory_level) AS min_inventory_level,
    MAX(inventory_level) AS max_inventory_level,
    SUM(units_sold) AS total_units_sold
FROM inventory_data
GROUP BY supplier_id
ORDER BY avg_inventory_level DESC;


-- 6. SUPPLIER REORDER ANALYSIS
-- Identify how frequently supplier-related records reach the reorder point.

SELECT
    supplier_id,
    COUNT(*) AS total_records,
    SUM(at_or_below_reorder_point) AS reorder_records,
    ROUND(
        SUM(at_or_below_reorder_point) * 100.0 / COUNT(*),
        2
    ) AS reorder_percentage
FROM inventory_data
GROUP BY supplier_id
ORDER BY reorder_percentage DESC;


-- 7. SUPPLIER STOCKOUT ANALYSIS
-- Check stockout records associated with each supplier.
-- NOTE: Current dataset has no stockout_flag = 1 records.

SELECT
    supplier_id,
    COUNT(*) AS total_records,
    SUM(stockout_flag) AS total_stockout_records,
    ROUND(
        SUM(stockout_flag) * 100.0 / COUNT(*),
        2
    ) AS stockout_percentage
FROM inventory_data
GROUP BY supplier_id
ORDER BY stockout_percentage DESC;


-- 8. SUPPLIER COST ANALYSIS
-- Compare average, minimum, and maximum product costs.

SELECT
    supplier_id,
    ROUND(AVG(unit_cost), 2) AS avg_unit_cost,
    MIN(unit_cost) AS min_unit_cost,
    MAX(unit_cost) AS max_unit_cost
FROM inventory_data
GROUP BY supplier_id
ORDER BY avg_unit_cost DESC;


-- 9. SUPPLIER INVENTORY VALUATION
-- Estimate the inventory value associated with each supplier.
-- This is based on daily inventory snapshots.

SELECT
    supplier_id,
    ROUND(AVG(inventory_level * unit_cost), 2)
        AS avg_daily_inventory_value,
    ROUND(MAX(inventory_level * unit_cost), 2)
        AS max_record_inventory_value
FROM inventory_data
GROUP BY supplier_id
ORDER BY avg_daily_inventory_value DESC;


-- 10. SUPPLIER DEMAND FORECAST ANALYSIS
-- Compare actual units sold with forecast demand.

SELECT
    supplier_id,
    SUM(units_sold) AS actual_units_sold,
    ROUND(SUM(demand_forecast), 2) AS forecast_demand,
    ROUND(
        SUM(demand_forecast) - SUM(units_sold),
        2
    ) AS forecast_difference
FROM inventory_data
GROUP BY supplier_id
ORDER BY forecast_difference DESC;


-- 11. SUPPLIER MONTHLY PERFORMANCE
-- Examine supplier sales activity month by month.

SELECT
    supplier_id,
    MONTH(date) AS month_number,
    MONTHNAME(date) AS month_name,
    SUM(units_sold) AS total_units_sold,
    ROUND(AVG(supplier_lead_time_days), 2)
        AS avg_lead_time_days
FROM inventory_data
GROUP BY
    supplier_id,
    MONTH(date),
    MONTHNAME(date)
ORDER BY
    supplier_id,
    month_number;


-- 12. SUPPLIER PERFORMANCE RANKING
-- Rank suppliers based on sales volume and delivery lead time.

SELECT
    supplier_id,
    SUM(units_sold) AS total_units_sold,
    ROUND(AVG(supplier_lead_time_days), 2)
        AS avg_lead_time_days,

    DENSE_RANK() OVER (
        ORDER BY SUM(units_sold) DESC
    ) AS sales_rank,

    DENSE_RANK() OVER (
        ORDER BY AVG(supplier_lead_time_days) ASC
    ) AS lead_time_rank

FROM inventory_data
GROUP BY supplier_id
ORDER BY sales_rank;
