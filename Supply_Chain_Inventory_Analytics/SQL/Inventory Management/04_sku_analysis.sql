USE inventory_management;


-- 1. OVERALL SKU PERFORMANCE

SELECT
    sku_id,
    COUNT(*) AS total_records,
    SUM(units_sold) AS total_units_sold,
    ROUND(AVG(units_sold), 2) AS average_units_sold,
    ROUND(AVG(inventory_level), 2) AS average_inventory_level,
    SUM(stockout_flag) AS total_stockout_records

FROM inventory_data

GROUP BY sku_id

ORDER BY total_units_sold DESC;


-- 2. TOP 10 BEST-SELLING SKUS

SELECT
    sku_id,
    SUM(units_sold) AS total_units_sold,
    ROUND(AVG(units_sold), 2) AS average_units_sold,
    SUM(demand_forecast) AS total_forecasted_demand

FROM inventory_data

GROUP BY sku_id

ORDER BY total_units_sold DESC

LIMIT 10;


-- 3. TOP 10 LOWEST-SELLING SKUS

SELECT
    sku_id,
    SUM(units_sold) AS total_units_sold,
    ROUND(AVG(units_sold), 2) AS average_units_sold,
    SUM(demand_forecast) AS total_forecasted_demand

FROM inventory_data

GROUP BY sku_id

ORDER BY total_units_sold ASC

LIMIT 10;


-- 4. SKU-WISE INVENTORY LEVEL ANALYSIS

SELECT
    sku_id,

    ROUND(AVG(inventory_level), 2)
        AS average_inventory_level,

    MIN(inventory_level) AS minimum_inventory_level,

    MAX(inventory_level) AS maximum_inventory_level,

    SUM(inventory_level) AS total_daily_inventory_snapshots

FROM inventory_data

GROUP BY sku_id

ORDER BY average_inventory_level DESC;


-- 5. SKU-WISE INVENTORY VALUATION

SELECT
    sku_id,

    ROUND(AVG(unit_cost), 2) AS average_unit_cost,

    ROUND(AVG(unit_price), 2) AS average_unit_price,

    ROUND(
        SUM(inventory_level * unit_cost),
        2
    ) AS inventory_cost_value,

    ROUND(
        SUM(inventory_level * unit_price),
        2
    ) AS inventory_sales_value

FROM inventory_data

GROUP BY sku_id

ORDER BY inventory_cost_value DESC;


-- 6. SKU-WISE STOCKOUT ANALYSIS

SELECT
    sku_id,

    COUNT(*) AS total_records,

    SUM(stockout_flag) AS total_stockout_records,

    ROUND(
        SUM(stockout_flag) * 100.0 / COUNT(*),
        2
    ) AS stockout_percentage,

    SUM(units_sold) AS total_units_sold

FROM inventory_data

GROUP BY sku_id

ORDER BY stockout_percentage DESC;


-- 7. SKU-WISE REORDER ANALYSIS

SELECT
    sku_id,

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

GROUP BY sku_id

ORDER BY reorder_required_percentage DESC;


-- 8. SKU-WISE PROFIT MARGIN ANALYSIS

SELECT
    sku_id,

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
    ) AS profit_margin_percentage

FROM inventory_data

GROUP BY sku_id

ORDER BY profit_margin_percentage DESC;


-- 9. SKU-WISE DEMAND FORECAST ANALYSIS

SELECT
    sku_id,

    SUM(units_sold) AS actual_units_sold,

    ROUND(SUM(demand_forecast), 2)
        AS total_forecasted_demand,

    ROUND(
        SUM(demand_forecast) - SUM(units_sold),
        2
    ) AS forecast_minus_actual,

    ROUND(
        (SUM(demand_forecast) - SUM(units_sold))
        * 100.0 / NULLIF(SUM(units_sold), 0),
        2
    ) AS forecast_difference_percentage

FROM inventory_data

GROUP BY sku_id

ORDER BY forecast_difference_percentage DESC;


-- 10. SKU-WISE SUPPLIER LEAD TIME ANALYSIS

SELECT
    sku_id,

    ROUND(AVG(supplier_lead_time_days), 2)
        AS average_lead_time_days,

    MIN(supplier_lead_time_days)
        AS minimum_lead_time_days,

    MAX(supplier_lead_time_days)
        AS maximum_lead_time_days,

    COUNT(DISTINCT supplier_id)
        AS total_suppliers

FROM inventory_data

GROUP BY sku_id

ORDER BY average_lead_time_days DESC;


-- 11. SKU-WISE WAREHOUSE DISTRIBUTION

SELECT
    sku_id,

    COUNT(DISTINCT warehouse_id)
        AS total_warehouses,

    SUM(units_sold) AS total_units_sold,

    ROUND(AVG(inventory_level), 2)
        AS average_inventory_level

FROM inventory_data

GROUP BY sku_id

ORDER BY total_warehouses DESC, total_units_sold DESC;


-- 12. SKU-WISE MONTHLY SALES TREND

SELECT
    sku_id,

    YEAR(date) AS year,

    MONTH(date) AS month_number,

    MONTHNAME(date) AS month_name,

    SUM(units_sold) AS total_units_sold,

    ROUND(SUM(demand_forecast), 2)
        AS total_forecasted_demand

FROM inventory_data

GROUP BY
    sku_id,
    YEAR(date),
    MONTH(date),
    MONTHNAME(date)

ORDER BY
    sku_id,
    year,
    month_number;
