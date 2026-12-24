
USE inventory_management;


-- 1. OVERALL INVENTORY SUMMARY

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT sku_id) AS total_skus,
    COUNT(DISTINCT warehouse_id) AS total_warehouses,
    COUNT(DISTINCT supplier_id) AS total_suppliers,
    COUNT(DISTINCT region) AS total_regions,
    MIN(date) AS first_date,
    MAX(date) AS last_date
FROM inventory_data;


-- 2. TOTAL UNITS SOLD

SELECT
    SUM(units_sold) AS total_units_sold,
    ROUND(AVG(units_sold), 2) AS average_units_sold,
    MAX(units_sold) AS maximum_units_sold,
    MIN(units_sold) AS minimum_units_sold
FROM inventory_data;


-- 3. INVENTORY LEVEL ANALYSIS

SELECT
    ROUND(AVG(inventory_level), 2) AS average_inventory_level,
    MAX(inventory_level) AS maximum_inventory_level,
    MIN(inventory_level) AS minimum_inventory_level,
    SUM(inventory_level) AS total_daily_inventory_snapshots
FROM inventory_data;


-- 4. INVENTORY VALUATION ANALYSIS

SELECT
    ROUND(SUM(inventory_level * unit_cost), 2)
        AS total_inventory_cost_value,

    ROUND(SUM(inventory_level * unit_price), 2)
        AS total_inventory_sales_value,

    ROUND(
        SUM(inventory_level * (unit_price - unit_cost)),
        2
    ) AS potential_inventory_profit

FROM inventory_data;


-- 5. UNIT COST AND SELLING PRICE ANALYSIS

SELECT
    ROUND(AVG(unit_cost), 2) AS average_unit_cost,
    ROUND(AVG(unit_price), 2) AS average_unit_price,

    ROUND(
        AVG(unit_price - unit_cost),
        2
    ) AS average_profit_per_unit,

    ROUND(
        AVG(
            (unit_price - unit_cost) / unit_price
        ) * 100,
        2
    ) AS average_profit_margin_percentage

FROM inventory_data;


-- 6. STOCKOUT ANALYSIS

SELECT
    COUNT(*) AS total_records,
    SUM(stockout_flag) AS total_stockout_records,

    COUNT(*) - SUM(stockout_flag)
        AS total_non_stockout_records,

    ROUND(
        SUM(stockout_flag) * 100.0 / COUNT(*),
        2
    ) AS stockout_percentage

FROM inventory_data;


-- 7. REORDER POINT ANALYSIS

SELECT
    COUNT(*) AS total_records,

    SUM(at_or_below_reorder_point)
        AS reorder_required_records,

    COUNT(*) - SUM(at_or_below_reorder_point)
        AS records_above_reorder_point,

    ROUND(
        SUM(at_or_below_reorder_point) * 100.0 / COUNT(*),
        2
    ) AS reorder_required_percentage

FROM inventory_data;


-- 8. SUPPLIER LEAD TIME ANALYSIS

SELECT
    ROUND(AVG(supplier_lead_time_days), 2)
        AS average_lead_time_days,

    MIN(supplier_lead_time_days)
        AS minimum_lead_time_days,

    MAX(supplier_lead_time_days)
        AS maximum_lead_time_days,

    ROUND(STDDEV(supplier_lead_time_days), 2)
        AS lead_time_standard_deviation

FROM inventory_data;


-- 9. DEMAND FORECAST ANALYSIS

SELECT
    ROUND(SUM(demand_forecast), 2)
        AS total_forecasted_demand,

    ROUND(AVG(demand_forecast), 2)
        AS average_forecasted_demand,

    MAX(demand_forecast)
        AS maximum_forecasted_demand,

    MIN(demand_forecast)
        AS minimum_forecasted_demand

FROM inventory_data;


-- 10. MONTHLY SALES AND DEMAND ANALYSIS

SELECT
    YEAR(date) AS year,
    MONTH(date) AS month_number,
    MONTHNAME(date) AS month_name,

    SUM(units_sold) AS total_units_sold,

    ROUND(SUM(demand_forecast), 2)
        AS total_forecasted_demand,

    ROUND(AVG(units_sold), 2)
        AS average_units_sold,

    ROUND(AVG(demand_forecast), 2)
        AS average_forecasted_demand

FROM inventory_data

GROUP BY
    YEAR(date),
    MONTH(date),
    MONTHNAME(date)

ORDER BY
    year,
    month_number;


-- 11. REGIONAL INVENTORY PERFORMANCE

SELECT
    region,

    COUNT(*) AS total_records,

    SUM(units_sold) AS total_units_sold,

    ROUND(AVG(inventory_level), 2)
        AS average_inventory_level,

    SUM(stockout_flag) AS total_stockout_records,

    ROUND(
        SUM(stockout_flag) * 100.0 / COUNT(*),
        2
    ) AS stockout_percentage,

    SUM(at_or_below_reorder_point)
        AS reorder_required_records

FROM inventory_data

GROUP BY region

ORDER BY total_units_sold DESC;


-- 12. PROMOTION IMPACT ANALYSIS

SELECT
    promotion_flag,

    COUNT(*) AS total_records,

    SUM(units_sold) AS total_units_sold,

    ROUND(AVG(units_sold), 2)
        AS average_units_sold,

    ROUND(AVG(unit_price), 2)
        AS average_unit_price,

    SUM(stockout_flag) AS total_stockout_records,

    ROUND(
        SUM(stockout_flag) * 100.0 / COUNT(*),
        2
    ) AS stockout_percentage

FROM inventory_data

GROUP BY promotion_flag

ORDER BY promotion_flag;



