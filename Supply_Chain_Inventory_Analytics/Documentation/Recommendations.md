# Business Recommendations – Supply Chain & Inventory Management Analytics

This document provides recommendations based on the findings from the DataCo Supply Chain and Inventory Management analyses.

# Part 1: DataCo Supply Chain Recommendations

## 1. Improve Market Performance Monitoring

**Finding:** Europe recorded the highest net sales, while Africa recorded the lowest.

**Recommendations:**
- Monitor sales performance across all markets.
- Investigate factors contributing to lower sales in Africa.
- Identify successful product and customer-segment combinations in high-performing markets.
- Evaluate opportunities to improve sales in lower-performing markets.

## 2. Strengthen Customer Segment Strategies

**Finding:** Consumer customers contributed approximately 52% of total net sales.

**Recommendations:**
- Maintain customer engagement strategies for the Consumer segment.
- Identify opportunities to increase Corporate and Home Office sales.
- Analyze purchasing patterns to develop targeted customer strategies.

## 3. Optimize Product Performance

**Finding:** The top 10 products contributed approximately 89.7% of total net sales.

**Recommendations:**
- Monitor the availability of high-revenue products.
- Identify products with strong sales but comparatively low profitability.
- Evaluate product-level performance before making inventory or pricing decisions.
- Review lower-performing products for possible improvement.

## 4. Improve Delivery Performance

**Finding:** Late delivery risk was recorded for approximately 54.82% of distinct orders.

**Recommendations:**
- Investigate the operational reasons behind late delivery risks.
- Review shipping-mode performance.
- Monitor First Class shipments because they recorded the highest late delivery rate.
- Compare actual and scheduled shipping durations regularly.
- Track delivery performance across markets and regions.

## 5. Review Discount Strategies

**Finding:** The overall discount rate was approximately 10.14%, with relatively uniform rates across markets.

**Recommendations:**
- Evaluate discounts alongside net sales and profitability.
- Review discount strategies by product sub-category and customer segment.
- Monitor whether discounts improve sales performance without unnecessarily reducing profit margins.

# Part 2: Inventory Management Recommendations

## 6. Improve Inventory Monitoring

**Finding:** The dataset recorded 5,041 reorder observations, representing 5.52% of records.

**Recommendations:**
- Regularly monitor inventory levels against reorder points.
- Prioritize SKUs approaching their reorder thresholds.
- Review frequently reordered SKUs.
- Establish consistent inventory monitoring practices across warehouses.

## 7. Optimize Regional Inventory Allocation

**Finding:** North recorded the highest reorder observation rate, followed by West.

**Recommendations:**
- Monitor inventory requirements in North and West more closely.
- Investigate SKUs contributing to higher reorder observations.
- Align regional stock allocation with observed demand patterns.
- Review inventory distribution periodically.

## 8. Prioritize High-Demand SKUs

**Finding:** SKU_18 recorded the highest total units sold.

**Recommendations:**
- Monitor high-demand SKUs regularly.
- Consider demand patterns when determining replenishment quantities.
- Review inventory availability for frequently sold products.
- Avoid excessive inventory accumulation for comparatively lower-demand SKUs.

## 9. Review Warehouse Inventory Distribution

**Finding:** WH_1 recorded the highest units sold, while WH_2 had the highest average inventory level.

**Recommendations:**
- Compare inventory levels with warehouse-level sales patterns.
- Review whether inventory is distributed appropriately across warehouses.
- Consider warehouse-specific lead times when planning replenishment.
- Monitor warehouses with higher reorder observations.

## 10. Monitor Supplier Lead Times

**Finding:** SUP_4 had the highest average lead time, while SUP_5 had the lowest.

**Recommendations:**
- Monitor suppliers with longer average lead times.
- Consider lead-time variability when setting reorder points.
- Review supplier-linked reorder observations.
- Evaluate supplier delivery consistency using additional delivery-performance data when available.

## 11. Improve Replenishment Planning

**Finding:** North recorded the highest reorder observation rate at 5.75%.

**Recommendations:**
- Prioritize replenishment monitoring in North and West.
- Review reorder thresholds for frequently reordered SKUs.
- Consider supplier lead times when planning replenishment.
- Establish regular reviews of inventory levels and reorder requirements.

## 12. Use Demand Trends for Inventory Planning

**Finding:** March recorded the highest monthly sales volume, while September recorded the lowest.

**Recommendations:**
- Use historical monthly sales patterns to support inventory planning.
- Prepare replenishment plans for higher-demand periods.
- Review stock levels during lower-demand periods.
- Compare actual demand with forecasts at matching time intervals to evaluate forecast performance.

## 13. Evaluate Promotion Effectiveness

**Finding:** Promotional records accounted for approximately 12.62% of total units sold, despite representing approximately 10.16% of records.

**Recommendations:**
- Evaluate promotional performance at the SKU and period level.
- Compare promotional and non-promotional sales using comparable products and time periods.
- Monitor revenue and profit alongside sales volume.
- Avoid assuming that promotions directly caused higher sales based only on this dataset.

## 14. Optimize Inventory Investment

**Finding:** Total calculated inventory value was approximately 525.24 million, with relatively similar inventory values across regions.

**Recommendations:**
- Monitor inventory value across regions and warehouses.
- Identify products with high inventory investment.
- Review stock allocation against demand patterns.
- Explore opportunities to reduce excess inventory while maintaining availability.

# Part 3: Future Improvements

The following improvements could strengthen the project and support more advanced analysis:

1. **Stockout Analysis:** Obtain meaningful stockout records to evaluate stockout frequency and operational impact.
2. **Forecast Accuracy:** Compare actual and forecast demand at matching daily or monthly intervals using MAE, MAPE, or RMSE where appropriate.
3. **Supplier Performance:** Incorporate purchase order dates, expected delivery dates, and actual delivery dates to evaluate supplier reliability.
4. **Inventory Optimization:** Develop inventory optimization methods using demand variability, lead time, and reorder-point calculations.
5. **Predictive Analytics:** Explore machine learning models for demand forecasting.
6. **Automated Reporting:** Implement automated data refresh and dashboard reporting.

# Conclusion

The recommendations focus on improving sales monitoring, delivery performance, inventory allocation, supplier lead-time management, and replenishment planning.

Implementing these recommendations would require additional operational data and business validation. The current analysis provides a foundation for identifying areas that deserve further investigation and supporting data-driven supply chain decisions.