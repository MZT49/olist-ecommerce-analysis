# Dataset Notes

## Source
- **Dataset:** Brazilian E-Commerce Public Dataset by Olist
- **Provider:** Kaggle
- **Files included:** All 9 CSVs included in the data folder

## Dataset Details
- **Time Period:** 2016-2018
- **Total Orders:** ~99,000
- **Tables:** 9 (customers, geolocation, order_items, order_payments, 
  order_reviews, orders, products, sellers, product_category_name_translation)

## Tables Used in Analysis
| Table | Purpose |
| --- | --- |
| orders | Order status and delivery dates |
| order_items | Product price and freight per order line |
| products | Product category codes |
| product_category_name_translation | Portuguese to English category names |
| customers | Customer state for regional analysis |
| order_reviews | Customer review scores (1-5) |
| geolocation | required for state-level analysis in PowerBI |
## Tables Not Used

- sellers - not relevant to business question
- order_payments - payment method not part of this analysis

## Data Cleaning & Notes
- Date columns stored as nvarchar - cast to DATETIME in SQL for comparison
- order_reviews imported with ~22,000 rows skipped due to malformed quote 
  characters in free-text comment fields. 77,000 rows retained, sufficient 
  for aggregate review score analysis
- product_category_name_translation joined to convert Portuguese category 
  names to English for readability
- Analysis limited to orders with status = 'delivered' for delivery 
  performance queries