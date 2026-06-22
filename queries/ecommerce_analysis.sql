--________________________________________--
-- Query 1: Revenue by Product Category
-- Business Question: Which product categories generate the most sales?
SELECT pt.product_category_name_english AS Category,
       ROUND(SUM(o.price ),2) AS Total_Sales,
       ROUND(SUM(o.freight_value ),2) AS Total_Freight,
       COUNT(o.order_id ) AS Total_Product_Sold
FROM order_items o
LEFT JOIN products p
     ON o.product_id = p.product_id 
LEFT JOIN product_category_name_translation pt
     ON p.product_category_name = pt.product_category_name
GROUP BY pt.product_category_name_english 
ORDER BY Total_Sales  DESC 
;  -- Finding: Health & Beauty leads at $1.26M total sales, followed closely by Watches & Gifts at $1.21M. Bed/Bath/Table has the highest freight 
   --          cost relative to sales, making it less efficient to ship than smaller, higher-value categories like Watches & Gifts.

--___________________________________--
-- Query 2: Revenue by Customer State
-- Business Question: Which Brazilian states drive the most sales?
SELECT c.customer_state ,
       ROUND(SUM(oi.price ),2) AS Total_Sales,
       ROUND(SUM(oi.freight_value ),2) AS Total_Freight,
       COUNT(oi.order_id ) AS Total_Product_Sold
FROM order_items oi
LEFT JOIN orders o 
     ON oi.order_id  = o.order_id  
LEFT JOIN customers c 
     ON o.customer_id = c.customer_id 
GROUP BY c.customer_state 
ORDER BY Total_Sales  DESC 
;  -- Finding: São Paulo (SP) generates $5.2M in sales, nearly 3x more than the next closest state (RJ at $1.82M).
   --           The business has heavy revenue concentration in a single state.

--________________________________________________--
-- Query 3: Delivery Performance - On-Time vs Late
-- Business Question: What percentage of orders are delivered late?
WITH Orders_DateTime AS 
(
SELECT order_id,
       CAST(order_purchase_timestamp AS DATETIME) AS Order_Date,
       CAST(order_delivered_customer_date AS DATETIME) AS Deliverd_Date,
       CAST(order_estimated_delivery_date AS DATETIME) AS Estimated_Date
FROM orders
WHERE order_status = 'delivered' 
)
SELECT *,
       ROUND(CAST(Total_Order AS FLOAT) / SUM(Total_Order) OVER(), 3) AS Deliverd_Ratio 
             -- Note: Used a window function (SUM() OVER()) to calculate each group's share of the total within the same query.
FROM 
(
SELECT CASE WHEN Deliverd_Date > Estimated_Date THEN 'Late'
            ELSE 'On-Time'
       END AS Delivery_Status,
       COUNT(order_id) AS Total_Order
FROM Orders_DateTime 
GROUP BY CASE WHEN Deliverd_Date > Estimated_Date THEN 'Late'
            ELSE 'On-Time'
       END ) AS Status_Table 
GROUP BY Delivery_Status,
         Total_Order
;  -- Finding: 8.1% of delivered orders (7,826 of 96,478) arrived later than the estimated delivery date promised to the customer.

--________________________________________________--
-- Query 4: Does Late Delivery Hurt Review Scores?
-- Business Question: Do late deliveries lead to lower customer satisfaction?
WITH Orders_DateTime AS 
(
SELECT order_id,
       CAST(order_delivered_customer_date AS DATETIME) AS Deliverd_Date,
       CAST(order_estimated_delivery_date AS DATETIME) AS Estimated_Date
FROM orders
WHERE order_status = 'delivered' 
)
SELECT CASE WHEN o.Deliverd_Date > o.Estimated_Date THEN 'Late'
            ELSE 'On-Time'
       END AS Delivery_Status,
       COUNT(r.review_score ) AS Total_Review,
       ROUND(AVG(CAST (r.review_score AS FLOAT)),1) AS satisfaction
FROM Orders_DateTime o
LEFT JOIN order_reviews r
     ON o.order_id = r.order_id 
GROUP BY CASE WHEN o.Deliverd_Date > o.Estimated_Date THEN 'Late'
            ELSE 'On-Time'
       END
;  -- Finding: On-time orders average a 4-star review, while late orders drop to a 2-star average. Late delivery roughly cuts customer 
   --          satisfaction in half.

--__________________________________________________--
-- Query 5: Average Review Score by Product Category
-- Business Question: Which product categories have the worst satisfaction?
SELECT pt.product_category_name_english AS Category,
       COUNT(o.order_id ) AS Total_Product_Sold,
       COUNT(r.review_score) AS Total_Review,
       ROUND(AVG(CAST (r.review_score AS FLOAT)),1) AS satisfaction
FROM order_items o
LEFT JOIN products p
     ON o.product_id = p.product_id 
LEFT JOIN product_category_name_translation pt
     ON p.product_category_name = pt.product_category_name
LEFT JOIN order_reviews r
     ON o.order_id = r.order_id 
GROUP BY pt.product_category_name_english 
HAVING COUNT(r.review_score) > 100 
      -- Note: Used HAVING to exclude categories with fewer than 100 reviews, avoiding misleading averages from small sample sizes.
ORDER BY Total_Product_Sold  DESC 
;  -- Finding: Satisfaction is consistent across categories, mostly between 3.7 and 4.2 stars, with no category showing a clear quality 
   --          problem. This means satisfaction is driven by delivery performance (see Query 4), not by product category.

