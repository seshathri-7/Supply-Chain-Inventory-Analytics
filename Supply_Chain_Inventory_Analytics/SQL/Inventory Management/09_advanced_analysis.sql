USE inventory_management;


/* =========================================================
   1. ABC ANALYSIS – SKU CLASSIFICATION BY SALES REVENUE
   ========================================================= */

WITH sku_revenue AS (
    SELECT
        sku_id,
        SUM(units_sold * unit_price) AS total_revenue
    FROM inventory_data
    GROUP BY sku_id
),
sku_ranking AS (
    SELECT
        sku_id,
        total_revenue,
        SUM(total_revenue) OVER () AS overall_revenue,
        SUM(total_revenue) OVER (
            ORDER BY total_revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue
    FROM sku_revenue
)
SELECT
    sku_id,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(
        cumulative_revenue / NULLIF(overall_revenue, 0) * 100,
        2
    ) AS cumulative_revenue_percentage,
    CASE
        WHEN cumulative_revenue / NULLIF(overall_revenue, 0) <= 0.80
            THEN 'A - High Value'
        WHEN cumulative_revenue / NULLIF(overall_revenue, 0) <= 0.95
            THEN 'B - Medium Value'
        ELSE 'C - Low Value'
    END AS abc_category
FROM sku_ranking
ORDER BY total_revenue DESC;


/* =========================================================
   2. ABC CATEGORY SUMMARY
   ========================================================= */

WITH sku_revenue AS (
    SELECT
        sku_id,
        SUM(units_sold * unit_price) AS total_revenue
    FROM inventory_data
    GROUP BY sku_id
),
sku_ranking AS (
    SELECT
        sku_id,
        total_revenue,
        SUM(total_revenue) OVER () AS overall_revenue,
        SUM(total_revenue) OVER (
            ORDER BY total_revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue
    FROM sku_revenue
),
abc_classification AS (
    SELECT
        sku_id,
        total_revenue,
        CASE
            WHEN cumulative_revenue / NULLIF(overall_revenue, 0) <= 0.80
                THEN 'A - High Value'
            WHEN cumulative_revenue / NULLIF(overall_revenue, 0) <= 0.95
                THEN 'B - Medium Value'
            ELSE 'C - Low Value'
        END AS abc_category
    FROM sku_ranking
)
SELECT
    abc_category,
    COUNT(*) AS total_skus,
    ROUND(SUM(total_revenue), 2) AS category_revenue,
    ROUND(
        SUM(total_revenue) /
        NULLIF((SELECT SUM(total_revenue) FROM sku_revenue), 0) * 100,
        2
    ) AS revenue_percentage
FROM abc_classification
GROUP BY abc_category
ORDER BY category_revenue DESC;


/* =========================================================
   3. PARETO ANALYSIS – REVENUE CONTRIBUTION BY SKU
   ========================================================= */

WITH sku_revenue AS (
    SELECT
        sku_id,
        SUM(units_sold * unit_price) AS total_revenue
    FROM inventory_data
    GROUP BY sku_id
),
pareto AS (
    SELECT
        sku_id,
        total_revenue,
        SUM(total_revenue) OVER (
            ORDER BY total_revenue DESC
        ) AS cumulative_revenue,
        SUM(total_revenue) OVER () AS overall_revenue
    FROM sku_revenue
)
SELECT
    sku_id,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(cumulative_revenue, 2) AS cumulative_revenue,
    ROUND(
        cumulative_revenue / NULLIF(overall_revenue, 0) * 100,
        2
    ) AS cumulative_percentage
FROM pareto
ORDER BY total_revenue DESC;


/* =========================================================
   4. INVENTORY TURNOVER PROXY BY SKU
   ========================================================= */

SELECT
    sku_id,
    SUM(units_sold) AS total_units_sold,
    ROUND(AVG(inventory_level), 2) AS average_inventory_level,
    ROUND(
        SUM(units_sold) /
        NULLIF(AVG(inventory_level), 0),
        2
    ) AS inventory_turnover_proxy
FROM inventory_data
GROUP BY sku_id
ORDER BY inventory_turnover_proxy DESC;


/* =========================================================
   5. INVENTORY EFFICIENCY BY WAREHOUSE
   ========================================================= */

SELECT
    warehouse_id,
    SUM(units_sold) AS total_units_sold,
    ROUND(AVG(inventory_level), 2) AS average_inventory_level,
    ROUND(
        SUM(units_sold) /
        NULLIF(AVG(inventory_level), 0),
        2
    ) AS inventory_turnover_proxy,
    ROUND(AVG(supplier_lead_time_days), 2) AS avg_supplier_lead_time
FROM inventory_data
GROUP BY warehouse_id
ORDER BY inventory_turnover_proxy DESC;


/* =========================================================
   6. SKU-WAREHOUSE INVENTORY RISK CLASSIFICATION
   ========================================================= */

SELECT
    sku_id,
    warehouse_id,
    ROUND(AVG(inventory_level), 2) AS avg_inventory_level,
    ROUND(AVG(reorder_point), 2) AS avg_reorder_point,
    SUM(at_or_below_reorder_point) AS reorder_observations,
    COUNT(*) AS total_observations,
    ROUND(
        SUM(at_or_below_reorder_point) /
        COUNT(*) * 100,
        2
    ) AS reorder_percentage,
    CASE
        WHEN SUM(at_or_below_reorder_point) /
             COUNT(*) >= 0.08
            THEN 'High Reorder Attention'
        WHEN SUM(at_or_below_reorder_point) /
             COUNT(*) >= 0.05
            THEN 'Moderate Reorder Attention'
        ELSE 'Low Reorder Attention'
    END AS inventory_risk_category
FROM inventory_data
GROUP BY
    sku_id,
    warehouse_id
ORDER BY
    reorder_percentage DESC;


/* =========================================================
   7. ESTIMATED GROSS MARGIN BY SKU
   ========================================================= */

SELECT
    sku_id,
    ROUND(SUM(units_sold * unit_price), 2) AS estimated_revenue,
    ROUND(SUM(units_sold * unit_cost), 2) AS estimated_cost,
    ROUND(
        SUM(units_sold * (unit_price - unit_cost)),
        2
    ) AS estimated_gross_margin,
    ROUND(
        SUM(units_sold * (unit_price - unit_cost)) /
        NULLIF(SUM(units_sold * unit_price), 0) * 100,
        2
    ) AS estimated_margin_percentage
FROM inventory_data
GROUP BY sku_id
ORDER BY estimated_gross_margin DESC;


/* =========================================================
   8. INVENTORY VALUE AT REORDER POINT
   ========================================================= */

SELECT
    warehouse_id,
    COUNT(*) AS reorder_observations,
    ROUND(
        SUM(inventory_level * unit_cost),
        2
    ) AS estimated_inventory_value_at_reorder_observations,
    ROUND(
        AVG(inventory_level * unit_cost),
        2
    ) AS avg_inventory_value_per_reorder_observation
FROM inventory_data
WHERE at_or_below_reorder_point = 1
GROUP BY warehouse_id
ORDER BY estimated_inventory_value_at_reorder_observations DESC;


/* =========================================================
   9. DEMAND VARIABILITY BY SKU
   ========================================================= */

SELECT
    sku_id,
    ROUND(AVG(units_sold), 2) AS avg_daily_demand,
    ROUND(STDDEV_POP(units_sold), 2) AS demand_standard_deviation,
    ROUND(
        STDDEV_POP(units_sold) /
        NULLIF(AVG(units_sold), 0),
        2
    ) AS demand_variability_ratio,
    CASE
        WHEN STDDEV_POP(units_sold) /
             NULLIF(AVG(units_sold), 0) >= 0.50
            THEN 'High Demand Variability'
        WHEN STDDEV_POP(units_sold) /
             NULLIF(AVG(units_sold), 0) >= 0.25
            THEN 'Moderate Demand Variability'
        ELSE 'Low Demand Variability'
    END AS demand_category
FROM inventory_data
GROUP BY sku_id
ORDER BY demand_variability_ratio DESC;


/* =========================================================
   10. SUPPLIER LEAD TIME AND REORDER RISK
   ========================================================= */

SELECT
    supplier_id,
    COUNT(*) AS total_observations,
    ROUND(AVG(supplier_lead_time_days), 2) AS avg_lead_time,
    ROUND(AVG(units_sold), 2) AS avg_daily_units_sold,
    SUM(at_or_below_reorder_point) AS reorder_observations,
    ROUND(
        SUM(at_or_below_reorder_point) /
        COUNT(*) * 100,
        2
    ) AS reorder_percentage,
    CASE
        WHEN AVG(supplier_lead_time_days) >= 8
             AND SUM(at_or_below_reorder_point) /
                 COUNT(*) >= 0.055
            THEN 'High Monitoring Priority'
        WHEN AVG(supplier_lead_time_days) >= 8
            THEN 'Monitor Lead Time'
        WHEN SUM(at_or_below_reorder_point) /
             COUNT(*) >= 0.055
            THEN 'Monitor Reorder Frequency'
        ELSE 'Normal Monitoring'
    END AS supplier_risk_category
FROM inventory_data
GROUP BY supplier_id
ORDER BY
    avg_lead_time DESC,
    reorder_percentage DESC;


/* =========================================================
   11. PROMOTION IMPACT ON SALES
   ========================================================= */

SELECT
    promotion_flag,
    CASE
        WHEN promotion_flag = 1 THEN 'Promotion'
        ELSE 'No Promotion'
    END AS promotion_status,
    COUNT(*) AS total_observations,
    SUM(units_sold) AS total_units_sold,
    ROUND(AVG(units_sold), 2) AS avg_daily_units_sold,
    ROUND(AVG(unit_price), 2) AS avg_unit_price,
    ROUND(
        SUM(units_sold * unit_price),
        2
    ) AS estimated_revenue
FROM inventory_data
GROUP BY promotion_flag
ORDER BY promotion_flag;


/* =========================================================
   12. OVERALL SKU PERFORMANCE RANKING
   ========================================================= */

WITH sku_performance AS (
    SELECT
        sku_id,
        SUM(units_sold) AS total_units_sold,
        ROUND(AVG(inventory_level), 2) AS avg_inventory,
        ROUND(AVG(supplier_lead_time_days), 2) AS avg_lead_time,
        SUM(at_or_below_reorder_point) AS reorder_observations,
        ROUND(
            SUM(units_sold * unit_price),
            2
        ) AS estimated_revenue,
        ROUND(
            SUM(units_sold * (unit_price - unit_cost)),
            2
        ) AS estimated_gross_margin
    FROM inventory_data
    GROUP BY sku_id
)
SELECT
    sku_id,
    total_units_sold,
    avg_inventory,
    avg_lead_time,
    reorder_observations,
    estimated_revenue,
    estimated_gross_margin,
    RANK() OVER (
        ORDER BY total_units_sold DESC
    ) AS sales_rank,
    RANK() OVER (
        ORDER BY estimated_revenue DESC
    ) AS revenue_rank,
    RANK() OVER (
        ORDER BY estimated_gross_margin DESC
    ) AS margin_rank
FROM sku_performance
ORDER BY sales_rank;

