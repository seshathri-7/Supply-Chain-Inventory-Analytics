# Supply Chain & Inventory Management Analytics

## Project Overview

The **Supply Chain & Inventory Management Analytics** project focuses on analyzing supply chain operations, sales performance, delivery risks, inventory levels, supplier lead times, and demand patterns using data analytics tools.

The project combines two datasets:

1. **DataCo Supply Chain Dataset** – Used to analyze order performance, sales, profitability, customer segments, products, and delivery operations.
2. **Inventory Management Dataset** – Used to analyze inventory levels, SKU performance, warehouse operations, supplier lead times, reorder requirements, promotions, and demand trends.

The objective is to transform raw operational data into meaningful business insights and interactive dashboards that support data-driven decision-making.

## Project Objectives

- Analyze sales, revenue, and profitability trends.
- Identify high-performing markets, products, and customer segments.
- Evaluate delivery performance and late delivery risks.
- Monitor inventory levels across regions, warehouses, and SKUs.
- Analyze supplier lead times and replenishment requirements.
- Identify inventory records approaching or falling below reorder points.
- Examine monthly demand and promotion patterns.
- Build interactive dashboards for business reporting and decision support.

## Tools & Technologies


- Python - Data exploration, cleaning, analysis, and visualization 
- Pandas - Data manipulation and preprocessing 
- NumPy - Numerical operations 
- Matplotlib & Seaborn - Data visualization 
- Excel - Data analysis, PivotTables, KPI calculations, and dashboards 
- MySQL - Database management, data validation, and SQL analysis 
- Power BI - Interactive dashboards and business intelligence 
- Git & GitHub - Version control and project documentation 

## Datasets

### 1. DataCo Supply Chain Dataset

- Cleaned records: **180,519
- Distinct orders: **65,752**
- Distinct customers: **20,652**
- Total quantity sold: **384,079**
- Net sales: **$33.05 million**
- Total sales: **$36.78 million**
- Total profit using `order_item_profit`: **$3.97 million**

### 2. Inventory Management Dataset

- Records: **91,250**
- Date range: **January 1, 2024 – December 30, 2024**
- SKUs: **50**
- Warehouses: **5**
- Suppliers: **10**
- Total units sold: **1,829,979**
- Reorder observations: **5,041**
- Reorder observation rate: **5.52%**
- Total calculated inventory value: **525.24 million**

## Project Workflow

### 1. Python – Data Exploration and Cleaning

Performed exploratory data analysis and preprocessing for both datasets.

Key activities:
- Inspected dataset dimensions, columns, and data types.
- Identified missing values and duplicate records.
- Checked data consistency and quality.
- Performed data cleaning and transformation.
- Created cleaned datasets for subsequent analysis.
- Generated visualizations to understand data distributions and trends.

### 2. Excel – Business Analysis and Dashboards

Used Excel for data analysis, PivotTables, KPI calculations, and interactive dashboard creation.

**DataCo Supply Chain Analysis:**
- Monthly sales trends.
- Market and customer segment analysis.
- Product and department profitability.
- Delivery status and shipping performance.
- Late delivery analysis.
- Discount analysis.

**Inventory Management Analysis:**
- Inventory overview.
- Regional inventory performance.
- SKU-wise inventory analysis.
- Warehouse performance.
- Supplier performance.
- Reorder analysis.
- Demand forecast analysis.
- Promotion analysis.
- Inventory value analysis.
- Monthly inventory trends.
- Supplier lead time analysis.

Created separate Excel dashboards to present important KPIs and business findings.

### 3. MySQL – Database and SQL Analysis

Imported cleaned datasets into MySQL and performed structured SQL analysis.

**DataCo Supply Chain:**
- Data exploration and validation.
- Sales and revenue analysis.
- Customer analysis.
- Product analysis.
- Shipping and delivery analysis.
- Advanced SQL analysis.

**Inventory Management:**
- Database setup and data validation.
- Inventory analysis.
- SKU analysis.
- Warehouse analysis.
- Supplier analysis.
- Reorder analysis.
- Demand forecasting analysis.
- Advanced SQL analysis.

Used SQL functions and techniques including:
- Aggregate functions.
- GROUP BY and HAVING.
- Joins.
- Subqueries.
- Common Table Expressions (CTEs).
- Window functions.
- Date functions.
- Conditional expressions.

### 4. Power BI – Interactive Dashboards

Developed interactive Power BI dashboards to communicate key business metrics and operational insights.

**DataCo Supply Chain Dashboard**

Dashboard pages:

1. **Overview** – Overall business performance and key KPIs.
2. **Sales & Performance** – Sales trends, profitability, markets, departments, and products.
3. **Delivery & Risk** – Delivery status, shipping performance, and late delivery risks.
4. **Product Analysis** – Product sales, quantity, and profitability.
5. **Inventory** – Inventory performance and related operational metrics.

Implemented KPI cards, charts, slicers, and page navigation to support interactive analysis.

## Key Business Insights

### DataCo Supply Chain

- Europe recorded the highest net sales among the analyzed markets.
- Consumer customers contributed approximately 52% of net sales.
- The top 10 products contributed approximately 89.7% of total net sales.
- Late delivery risk was recorded for approximately 54.82% of distinct orders using the `late_delivery_risk` field.
- First Class shipping had the highest late delivery rate among shipping modes.
- Discount rates across markets were relatively uniform, at approximately 10.14% overall.

### Inventory Management

- The dataset recorded approximately 1.83 million units sold across 50 SKUs and five warehouses.
- North recorded the highest reorder observation rate among regions.
- SKU_18 recorded the highest total units sold.
- WH_1 recorded the highest warehouse-linked units sold.
- SUP_4 had the highest average supplier lead time.
- March recorded the highest monthly sales volume, while September recorded the lowest.
- Total calculated inventory value was approximately 525.24 million dataset currency units.

## Data Limitations

- The Inventory Management dataset contains a `stockout_flag` field with zero values across all records. Therefore, meaningful stockout-performance analysis is not possible using this field.
- Monthly demand forecast accuracy requires comparing actual demand and forecast values at matching time intervals.
- Reorder observations represent records at or below the reorder point; they should not be interpreted as confirmed stockouts.
- Supplier-linked unit sales and reorder observations do not independently establish supplier quality or reliability.


## Skills Demonstrated

- Exploratory Data Analysis (EDA)
- Data Cleaning and Preprocessing
- Data Validation
- Python Data Analysis
- SQL Querying and Database Management
- Excel PivotTables and Dashboard Development
- Power BI Dashboard Development
- DAX Measures and KPI Calculations
- Business Intelligence
- Sales and Profitability Analysis
- Inventory and Reorder Analysis
- Supplier and Warehouse Analysis
- Data Visualization
- Business Insight Generation

## Conclusion

This project demonstrates an end-to-end data analytics workflow, from raw data exploration and cleaning to SQL analysis, Excel reporting, and interactive Power BI dashboards.

By combining supply chain and inventory datasets, the project provides insights into sales performance, delivery operations, inventory distribution, supplier lead times, and replenishment requirements.

The analysis demonstrates how data analytics can support operational monitoring, inventory planning, and informed business decisions.


## Author

SESHATHRI R

Computer Science and Engineering Graduate

Interested in Data Analytics, Data Engineering, Data Science, and Software Development.