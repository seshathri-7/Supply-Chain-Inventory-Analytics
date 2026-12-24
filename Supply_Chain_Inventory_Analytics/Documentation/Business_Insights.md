# Business Insights – Supply Chain & Inventory Management Analytics

This document summarizes the important findings identified through Python, Excel, MySQL, and Power BI analysis.

# Part 1: DataCo Supply Chain Analysis

## 1. Monthly Sales Trend

- Total net sales reached approximately $33.05 million.
- Sales remained broadly stable during 2015 and 2016.
- Some months in 2017 recorded stronger sales performance.
- 2018 represents a partial period and should not be compared directly with complete years.

## 2. Market Analysis

- Europe recorded the highest net sales at approximately $9.8 million.
- LATAM followed with approximately $9.2 million.
- Pacific Asia contributed approximately $7.4 million.
- Africa recorded the lowest net sales at approximately $2.1 million.
- LATAM recorded the highest quantity sold.

## 3. Customer Segment Analysis

Customer Segment  Net Sales  Contribution 

   Consumer        $17.2M       52.0% 
   Corporate       $10.0M       30.2% 
   Home Office     $5.9M        17.8% 

Consumer customers contributed the largest share of net sales.

## 4. Product Analysis

- Fishing recorded the highest net sales among product sub-categories.
- The top 10 products contributed approximately 89.7% of total net sales.
- Perfect Fitness Perfect Rip Deck recorded the highest quantity sold among the top 10 products.
- Product sales and profitability varied across sub-categories.

## 5. Profitability Analysis

- Europe recorded the highest estimated profit among markets.
- LATAM was the second-highest market by estimated profit.
- Fan Shop contributed the largest share of estimated department profit.
- Consumer customers contributed approximately 52.3% of estimated profit.

*Note: Excel estimated profit uses `estimated_line_profit`, while SQL total profit uses `order_item_profit`. These are different fields.*

## 6. Delivery Status Analysis

 Delivery Status        Order Items   Contribution 

   Late delivery          98,977        54.83% 
   Advance shipping       41,592        23.04% 
   Shipping on time       32,196        17.83% 
   Shipping canceled      7,754         4.30% 

Late delivery represents the largest delivery-status category by order-item count.

## 7. Shipping Performance

- Average actual shipping duration was approximately 3.50 days.
- Average scheduled shipping duration was approximately 2.93 days.
- Actual shipping duration exceeded scheduled duration by approximately 0.57 days on average.
- First Class shipping recorded the highest late delivery rate at approximately 95.32%.
- Standard Class recorded the lowest late delivery rate at approximately 38.07%.

## 8. Discount Analysis

- Overall discount amount was approximately $3.73 million.
- Overall discount rate was approximately 10.14%.
- Discount rates were relatively uniform across markets.
- Corporate customers recorded the highest discount rate among customer segments.

# Part 2: Inventory Management Analysis

## 9. Inventory Overview

- The dataset contains 91,250 records.
- Total units sold reached 1,829,979.
- The analysis covers 50 SKUs, five warehouses, and ten suppliers.
- Average inventory level was approximately 471.52.
- There were 5,041 reorder observations, representing 5.52% of records.

## 10. Regional Inventory Performance

- East recorded the highest units sold at 459,961.
- West recorded the lowest units sold at 453,215.
- North recorded the highest reorder observations at 1,322.
- South recorded the lowest reorder observations at 1,213.

## 11. SKU-wise Inventory Performance

- SKU_18 recorded the highest units sold at 37,234.
- SKU_6 recorded the lowest units sold at 36,213.
- SKU_41 recorded the highest average inventory level.
- SKU_50 recorded the lowest average inventory level.
- SKU_14 and SKU_20 recorded the highest reorder observations, with 107 each.

## 12. Warehouse Performance

- WH_1 recorded the highest units sold at 366,902.
- WH_5 recorded the lowest units sold at 365,114.
- WH_2 recorded the highest average inventory level.
- WH_3 recorded the lowest average inventory level.
- WH_4 had the longest average supplier lead time at 8.48 days.
- WH_5 had the shortest average supplier lead time at 6.76 days.

## 13. Supplier Performance

- SUP_7 recorded the highest supplier-linked units sold at 248,830.
- SUP_9 recorded the lowest supplier-linked units sold at 117,259.
- SUP_4 had the highest average lead time at 8.64 days.
- SUP_5 had the lowest average lead time at approximately 6.96 days.
- SUP_7 recorded the highest reorder observations at 681.

## 14. Reorder Analysis by Region

Region   Reorder Observations    Reorder Rate

East          1,220                 5.32% 
North         1,322                 5.75% 
South         1,213                 5.34% 
West          1,286                 5.69% 

Total         5,041                 5.52% 

North recorded the highest reorder observation rate, followed by West.

## 15. Demand Forecast Analysis

- South recorded the highest average demand forecast at approximately 20.15.
- North recorded the lowest average demand forecast at approximately 20.02.
- Regional average demand forecast values were relatively similar.

## 16. Promotion Analysis

- Promotional records represented approximately 10.16% of all records.
- Promotional records accounted for approximately 12.62% of total units sold.
- Non-promotional records accounted for approximately 87.38% of total units sold.
- Average unit price and unit cost were slightly higher in promotional records.

These results show an association between promotion status and recorded sales volume, but do not establish that promotions caused higher sales.

## 17. Inventory Value Analysis

- Total calculated inventory value was approximately 525.24 million.
- North recorded the highest total inventory value at approximately 132.15 million.
- West recorded the lowest total inventory value at approximately 130.40 million.
- Regional inventory values were relatively similar.

## 18. Monthly Inventory Trend

- March recorded the highest monthly sales volume at 231,596 units.
- September recorded the lowest monthly sales volume at 76,304 units.
- Monthly sales generally declined from March to September.
- Sales began recovering from October and reached 131,925 units in December.
- March recorded the highest reorder observations at 646.
- October recorded the lowest reorder observations at 223.

## 19. Supplier Lead Time Analysis

- Overall average supplier lead time was approximately 7.98 days.
- SUP_4 recorded the highest average lead time at 8.64 days.
- SUP_5 recorded the lowest average lead time at 6.96 days.
- Maximum lead time reached 14 days for most suppliers.
- Minimum lead time ranged from two to three days.

# Data Limitations

1. The `stockout_flag` column contains only zero values. Therefore, meaningful stockout-performance analysis cannot be performed.
2. Reorder observations indicate records at or below the reorder point, not confirmed stockouts.
3. Demand forecast accuracy requires actual demand and forecast values aligned at matching time intervals.
4. Supplier-linked sales and reorder observations do not independently establish supplier quality or reliability.
5. The 2018 DataCo sales period is incomplete and should be interpreted accordingly.
6. Excel estimated profit and SQL profit use different source columns and should not be treated as identical.