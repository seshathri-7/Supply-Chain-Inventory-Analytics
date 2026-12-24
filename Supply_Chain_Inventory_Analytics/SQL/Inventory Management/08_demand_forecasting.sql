USE inventory_management;

-- 1. OVERALL ACTUAL DEMAND VS FORECAST DEMAND
-- Compare total actual units sold with total forecast demand.

SELECT
    SUM(units_sold) AS actual_units_sold,
    ROUND(SUM(demand_forecast), 2) AS forecast_demand,
    ROUND(
        SUM(demand_forecast) - SUM(units_sold),
        2
    ) AS forecast_difference,
    ROUND(
        (SUM(demand_forecast) - SUM(units_sold))
        * 100.0 / NULLIF(SUM(units_sold), 0),
        2
    ) AS forecast_difference_percentage
FROM inventory_data;


-- 2. FORECAST ANALYSIS BY SKU
-- Compare actual demand and forecast demand for each SKU.

SELECT
    sku_id,
    SUM(units_sold) AS actual_units_sold,
    ROUND(SUM(demand_forecast), 2) AS forecast_demand,
    ROUND(
        SUM(demand_forecast) - SUM(units_sold),
        2
    ) AS forecast_difference
FROM inventory_data
GROUP BY sku_id
ORDER BY forecast_difference DESC;


-- 3. TOP 10 SKUs WITH HIGHEST POSITIVE FORECAST DIFFERENCE
-- Identify SKUs where forecast demand exceeds actual sales most.

SELECT
    sku_id,
    SUM(units_sold) AS actual_units_sold,
    ROUND(SUM(demand_forecast), 2) AS forecast_demand,
    ROUND(
        SUM(demand_forecast) - SUM(units_sold),
        2
    ) AS forecast_difference
FROM inventory_data
GROUP BY sku_id
HAVING SUM(demand_forecast) > SUM(units_sold)
ORDER BY forecast_difference DESC
LIMIT 10;


-- 4. TOP 10 SKUs WITH HIGHEST NEGATIVE FORECAST DIFFERENCE
-- Identify SKUs where forecast demand is below actual sales.

SELECT
    sku_id,
    SUM(units_sold) AS actual_units_sold,
    ROUND(SUM(demand_forecast), 2) AS forecast_demand,
    ROUND(
        SUM(demand_forecast) - SUM(units_sold),
        2
    ) AS forecast_difference
FROM inventory_data
GROUP BY sku_id
HAVING SUM(demand_forecast) < SUM(units_sold)
ORDER BY forecast_difference ASC
LIMIT 10;


-- 5. FORECAST ANALYSIS BY WAREHOUSE
-- Compare forecast and actual demand across warehouses.

SELECT
    warehouse_id,
    SUM(units_sold) AS actual_units_sold,
    ROUND(SUM(demand_forecast), 2) AS forecast_demand,
    ROUND(
        SUM(demand_forecast) - SUM(units_sold),
        2
    ) AS forecast_difference,
    ROUND(
        (SUM(demand_forecast) - SUM(units_sold))
        * 100.0 / NULLIF(SUM(units_sold), 0),
        2
    ) AS forecast_difference_percentage
FROM inventory_data
GROUP BY warehouse_id
ORDER BY forecast_difference DESC;


-- 6. FORECAST ANALYSIS BY REGION
-- Compare forecast demand and actual demand across regions.

SELECT
    region,
    SUM(units_sold) AS actual_units_sold,
    ROUND(SUM(demand_forecast), 2) AS forecast_demand,
    ROUND(
        SUM(demand_forecast) - SUM(units_sold),
        2
    ) AS forecast_difference,
    ROUND(
        (SUM(demand_forecast) - SUM(units_sold))
        * 100.0 / NULLIF(SUM(units_sold), 0),
        2
    ) AS forecast_difference_percentage
FROM inventory_data
GROUP BY region
ORDER BY forecast_difference DESC;


-- 7. MONTHLY ACTUAL DEMAND VS FORECAST DEMAND
-- Examine monthly forecast trends throughout the year.

SELECT
    YEAR(date) AS year_number,
    MONTH(date) AS month_number,
    MONTHNAME(date) AS month_name,
    SUM(units_sold) AS actual_units_sold,
    ROUND(SUM(demand_forecast), 2) AS forecast_demand,
    ROUND(
        SUM(demand_forecast) - SUM(units_sold),
        2
    ) AS forecast_difference
FROM inventory_data
GROUP BY
    YEAR(date),
    MONTH(date),
    MONTHNAME(date)
ORDER BY year_number, month_number;


-- 8. DAILY FORECAST ERROR
-- Calculate daily forecast error for the complete dataset.

SELECT
    date,
    SUM(units_sold) AS actual_units_sold,
    ROUND(SUM(demand_forecast), 2) AS forecast_demand,
    ROUND(
        SUM(demand_forecast) - SUM(units_sold),
        2
    ) AS forecast_error,
    ROUND(
        ABS(SUM(demand_forecast) - SUM(units_sold)),
        2
    ) AS absolute_forecast_error
FROM inventory_data
GROUP BY date
ORDER BY date;


-- 9. MEAN ABSOLUTE ERROR (MAE)
-- Calculate average absolute daily forecast error.
-- Daily values are aggregated across all SKUs and warehouses.

WITH daily_forecast AS (
    SELECT
        date,
        SUM(units_sold) AS actual_units_sold,
        SUM(demand_forecast) AS forecast_demand
    FROM inventory_data
    GROUP BY date
)
SELECT
    ROUND(
        AVG(ABS(forecast_demand - actual_units_sold)),
        2
    ) AS mean_absolute_error
FROM daily_forecast;


-- 10. MEAN ABSOLUTE PERCENTAGE ERROR (MAPE)
-- Calculate average daily absolute percentage error.
-- Days with zero actual demand are excluded.

WITH daily_forecast AS (
    SELECT
        date,
        SUM(units_sold) AS actual_units_sold,
        SUM(demand_forecast) AS forecast_demand
    FROM inventory_data
    GROUP BY date
)
SELECT
    ROUND(
        AVG(
            ABS(forecast_demand - actual_units_sold)
            / NULLIF(actual_units_sold, 0)
        ) * 100,
        2
    ) AS mean_absolute_percentage_error
FROM daily_forecast
WHERE actual_units_sold > 0;


-- 11. SKU-LEVEL FORECAST ACCURACY
-- Calculate MAE and MAPE for each SKU.
-- MAPE excludes observations where actual units sold are zero.

SELECT
    sku_id,
    SUM(units_sold) AS actual_units_sold,
    ROUND(SUM(demand_forecast), 2) AS forecast_demand,

    ROUND(
        AVG(ABS(demand_forecast - units_sold)),
        2
    ) AS mean_absolute_error,

    ROUND(
        AVG(
            ABS(demand_forecast - units_sold)
            / NULLIF(units_sold, 0)
        ) * 100,
        2
    ) AS mean_absolute_percentage_error

FROM inventory_data
GROUP BY sku_id
ORDER BY mean_absolute_percentage_error ASC;


-- 12. FORECAST PERFORMANCE RANKING
-- Rank SKUs using their mean absolute percentage error.
-- Lower MAPE indicates better forecast accuracy.

WITH sku_accuracy AS (
    SELECT
        sku_id,

        ROUND(
            AVG(ABS(demand_forecast - units_sold)),
            2
        ) AS mean_absolute_error,

        ROUND(
            AVG(
                ABS(demand_forecast - units_sold)
                / NULLIF(units_sold, 0)
            ) * 100,
            2
        ) AS mean_absolute_percentage_error

    FROM inventory_data
    GROUP BY sku_id
)
SELECT
    sku_id,
    mean_absolute_error,
    mean_absolute_percentage_error,

    DENSE_RANK() OVER (
        ORDER BY mean_absolute_percentage_error ASC
    ) AS forecast_accuracy_rank

FROM sku_accuracy
ORDER BY forecast_accuracy_rank;
