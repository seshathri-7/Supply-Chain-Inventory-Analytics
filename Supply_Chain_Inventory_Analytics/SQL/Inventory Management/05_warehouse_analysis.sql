USE inventory_management;


-- 1. OVERALL WAREHOUSE PERFORMANCE

SELECT
    warehouse_id,

    COUNT(*) AS total_records,

    COUNT(DISTINCT sku_id) AS total_skus,

    COUNT(DISTINCT supplier_id) AS total_suppliers,

    SUM(units_sold) AS total_units_sold,

    ROUND(AVG(inventory_level), 2)
        AS average_inventory_level,

    SUM(stockout_flag) AS total_stockout_records

FROM inventory_data

GROUP BY warehouse_id

ORDER BY total_units_sold DESC;


-- 2. WAREHOUSE-WISE INVENTORY LEVEL ANALYSIS

SELECT
    warehouse_id,

    ROUND(AVG(inventory_level), 2)
        AS average_inventory_level,

    MIN(inventory_level) AS minimum_inventory_level,

    MAX(inventory_level) AS maximum_inventory_level,

    SUM(inventory_level) AS total_daily_inventory_snapshots

FROM inventory_data

GROUP BY warehouse_id

ORDER BY average_inventory_level DESC;


-- 3. WAREHOUSE-WISE INVENTORY VALUATION

SELECT
    warehouse_id,

    ROUND(
        SUM(inventory_level * unit_cost),
        2
    ) AS inventory_cost_value,

    ROUND(
        SUM(inventory_level * unit_price),
        2
    ) AS inventory_sales_value,

    ROUND(
        SUM(inventory_level * (unit_price - unit_cost)),
        2
    ) AS potential_inventory_profit

FROM inventory_data

GROUP BY warehouse_id

ORDER BY inventory_cost_value DESC;


-- 4. WAREHOUSE-WISE STOCKOUT ANALYSIS

SELECT
    warehouse_id,

    COUNT(*) AS total_records,

    SUM(stockout_flag) AS total_stockout_records,

    ROUND(
        SUM(stockout_flag) * 100.0 / COUNT(*),
        2
    ) AS stockout_percentage,

    SUM(units_sold) AS total_units_sold

FROM inventory_data

GROUP BY warehouse_id

ORDER BY stockout_percentage DESC;


-- 5. WAREHOUSE-WISE REORDER ANALYSIS

SELECT
    warehouse_id,

    COUNT(*) AS total_records,

    SUM(at_or_below_reorder_point)
        AS reorder_required_records,

    ROUND(
        SUM(at_or_below_reorder_point) * 100.0 / COUNT(*),
        2
    ) AS reorder_required_percentage,

    ROUND(AVG(inventory_level), 2)
        AS average_inventory_level,

    ROUND(AVG(reorder_point), 2)
        AS average_reorder_point

FROM inventory_data

GROUP BY warehouse_id

ORDER BY reorder_required_percentage DESC;


-- 6. WAREHOUSE-WISE SALES PERFORMANCE BY REGION

SELECT
    warehouse_id,

    region,

    SUM(units_sold) AS total_units_sold,

    ROUND(AVG(units_sold), 2)
        AS average_units_sold,

    ROUND(AVG(inventory_level), 2)
        AS average_inventory_level

FROM inventory_data

GROUP BY
    warehouse_id,
    region

ORDER BY
    warehouse_id,
    total_units_sold DESC;


-- 7. WAREHOUSE-WISE SKU DISTRIBUTION

SELECT
    warehouse_id,

    COUNT(DISTINCT sku_id) AS total_skus,

    SUM(units_sold) AS total_units_sold,

    ROUND(AVG(inventory_level), 2)
        AS average_inventory_level,

    SUM(stockout_flag) AS total_stockout_records

FROM inventory_data

GROUP BY warehouse_id

ORDER BY total_skus DESC;


-- 8. WAREHOUSE-WISE SUPPLIER DISTRIBUTION

SELECT
    warehouse_id,

    COUNT(DISTINCT supplier_id) AS total_suppliers,

    ROUND(AVG(supplier_lead_time_days), 2)
        AS average_supplier_lead_time,

    MIN(supplier_lead_time_days)
        AS minimum_supplier_lead_time,

    MAX(supplier_lead_time_days)
        AS maximum_supplier_lead_time

FROM inventory_data

GROUP BY warehouse_id

ORDER BY average_supplier_lead_time DESC;


-- 9. WAREHOUSE-WISE DEMAND FORECAST ANALYSIS

SELECT
    warehouse_id,

    SUM(units_sold) AS actual_units_sold,

    ROUND(SUM(demand_forecast), 2)
        AS total_forecasted_demand,

    ROUND(
        SUM(demand_forecast) - SUM(units_sold),
        2
    ) AS forecast_minus_actual

FROM inventory_data

GROUP BY warehouse_id

ORDER BY forecast_minus_actual DESC;


-- 10. WAREHOUSE-WISE MONTHLY SALES TREND

SELECT
    warehouse_id,

    YEAR(date) AS year,

    MONTH(date) AS month_number,

    MONTHNAME(date) AS month_name,

    SUM(units_sold) AS total_units_sold,

    ROUND(AVG(inventory_level), 2)
        AS average_inventory_level,

    SUM(stockout_flag) AS total_stockout_records

FROM inventory_data

GROUP BY
    warehouse_id,
    YEAR(date),
    MONTH(date),
    MONTHNAME(date)

ORDER BY
    warehouse_id,
    year,
    month_number;


-- 11. WAREHOUSE-WISE PROMOTION ANALYSIS

SELECT
    warehouse_id,

    promotion_flag,

    COUNT(*) AS total_records,

    SUM(units_sold) AS total_units_sold,

    ROUND(AVG(units_sold), 2)
        AS average_units_sold,

    SUM(stockout_flag) AS total_stockout_records

FROM inventory_data

GROUP BY
    warehouse_id,
    promotion_flag

ORDER BY
    warehouse_id,
    promotion_flag;


-- 12. WAREHOUSE PERFORMANCE RANKING

SELECT
    warehouse_id,

    SUM(units_sold) AS total_units_sold,

    ROUND(AVG(inventory_level), 2)
        AS average_inventory_level,

    ROUND(
        SUM(stockout_flag) * 100.0 / COUNT(*),
        2
    ) AS stockout_percentage,

    RANK() OVER (
        ORDER BY SUM(units_sold) DESC
    ) AS sales_rank,

    RANK() OVER (
        ORDER BY
            SUM(stockout_flag) * 100.0 / COUNT(*) ASC
    ) AS stockout_performance_rank

FROM inventory_data

GROUP BY warehouse_id

ORDER BY sales_rank;
