-- 1. CREATE DATABASE

CREATE DATABASE IF NOT EXISTS inventory_management;


-- 2. SELECT DATABASE

USE inventory_management;


-- 3. CREATE INVENTORY TABLE


CREATE TABLE IF NOT EXISTS inventory_data (

    date DATE,

    sku_id VARCHAR(50),

    warehouse_id VARCHAR(50),

    supplier_id VARCHAR(50),

    region VARCHAR(100),

    units_sold INT,

    inventory_level INT,

    supplier_lead_time_days INT,

    reorder_point INT,

    order_quantity INT,

    unit_cost DECIMAL(12,2),

    unit_price DECIMAL(12,2),

    promotion_flag TINYINT,

    stockout_flag TINYINT,

    demand_forecast DECIMAL(12,2),

    at_or_below_reorder_point TINYINT

);



-- 4. VERIFY DATABASE


SELECT DATABASE() AS current_database;



-- 5. VERIFY TABLE STRUCTURE


DESCRIBE inventory_data;



-- 6. CHECK TOTAL RECORDS


SELECT
    COUNT(*) AS total_records
FROM inventory_data;



-- 7. PREVIEW INVENTORY DATA


SELECT *
FROM inventory_data
LIMIT 10;



-- 8. CHECK DATE RANGE


SELECT
    MIN(date) AS first_date,
    MAX(date) AS last_date
FROM inventory_data;



-- 9. CHECK UNIQUE INVENTORY ENTITIES


SELECT
    COUNT(DISTINCT sku_id) AS total_skus,

    COUNT(DISTINCT warehouse_id) AS total_warehouses,

    COUNT(DISTINCT supplier_id) AS total_suppliers,

    COUNT(DISTINCT region) AS total_regions

FROM inventory_data;
