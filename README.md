# Olist E-Commerce Analysis

A SQL and Power BI portfolio project analysing revenue drivers and delivery performance for a Brazilian online retailer, answering the question:

> **Which product categories and regions drive the most revenue, and where is delivery performance hurting customer satisfaction?**

**Tools:** SQL Server · DBeaver · Power BI  
**Dataset:** Brazilian E-Commerce Public Dataset by Olist – ~99,000 orders · 9 tables

---

## Business Question

> *“Which product categories and regions drive the most revenue, and where is delivery performance hurting customer satisfaction?”*

---

## Dashboard Overview

![Dashboard](image/dashboard.png)

The dashboard shows 113K orders generating **$14M** in total sales, an **on‑time delivery rate of 91.9%**, and an overall average review score of **4 stars**. It breaks revenue down by product category and state, highlights the impact of late delivery on customer satisfaction, and checks whether satisfaction varies by product category.

---

## Analysis & Findings

### 1. Revenue by Product Category

![Sales by Category](image/sales_by_category.png)

**What I did:**  
Joined `order_items`, `products` and `product_category_name_translation` to calculate total sales (price + freight) per category, keeping freight separate to understand shipping efficiency.

**What I found:**
- **Health & Beauty** leads at **$1.26M** in total sales, followed by **Watches & Gifts** at **$1.21M**
- Despite its high sales volume, **Bed, Bath & Table** carries a **19.7% freight‑to‑sales ratio** (over twice that of Watches & Gifts at 8.3%), pointing to a shipping‑efficiency problem for bulky items
- Categories with high freight burdens need a logistics review, they may be less profitable than they first appear

---

### 2. Revenue by State (Region)

![Sales by State](image/sales_by_state.png)

**What I did:**  
Joined `order_items`, `orders` and `customers` (LEFT JOIN to preserve unmatched rows) to aggregate sales by customer state and visualise geographic distribution on a map.

**What I found:**
- **São Paulo (SP) alone generates $5.2M**  nearly 3× more than the next state, Rio de Janeiro ($1.82M)
- The top 3 states (SP, RJ, MG) account for a disproportionate share of revenue
- Extreme **revenue concentration in a single state** means any regional disruption in SP would have an outsized impact on the business

---

### 3. Delivery Performance - On‑Time vs Late

![Delivery Rate](image/delivery_rate.png)

**What I did:**  
Filtered `orders` to `delivered` status, cast timestamps with a CTE, and compared actual delivery date against the promised date. Used a window function (`SUM() OVER()`) to compute percentage directly in the query.

**What I found:**
- **91.9% of orders arrive on time**; 8.1% (7,826 orders) are **delivered later than promised**
- This is broadly in line with e‑commerce benchmarks, but still represents nearly 1 in every 12 orders
- The business has a credibility problem when an estimated delivery date is missed, the next query quantifies this

---

### 4. Does Late Delivery Hurt Customer Satisfaction?

![Delivery vs Rating](image/delivery_rating.png)

**What I did:**  
Extended the CTE from Query 3, JOINed `order_reviews`, and calculated the average review score for on‑time vs late deliveries.

**What I found:**
- **On‑time orders average 4 stars** (out of 5)
- **Late orders average just 2 stars**  a 2‑point gap, cutting satisfaction in half
- This is the **single most important finding** of the project: delivery reliability, not product quality, is the primary driver of poor customer feedback

---

### 5. Satisfaction by Product Category

![Category Satisfaction](image/category_rating.png)

**What I did:**  
Joined `order_items`, `products`, `product_category_name_translation` and `order_reviews`, then calculated average review score per category. Filtered to categories with **>100 reviews** (HAVING) to avoid small‑sample noise.

**What I found:**
- Satisfaction scores are remarkably **consistent across all major categories**, all falling in a tight **3.7-4.1 range**
- No single product category stands out as a quality disaster
- Combined with Finding 4, this confirms that **satisfaction is driven by delivery performance, not by what people buy**

---

## Recommendation

See [`docs/recommendation.md`](docs/recommendation.md) for full findings, root‑cause analysis, and concrete action steps.  
The core takeaway: **fix delivery promises before changing products or prices**.

---

## Repository Structure

olist-ecommerce-analysis/  
├── README.md  
├── recommendation.md  
├── queries/  
│   └── ecommerce_analysis.sql  
├── dashboard/  
│   └── olist_dashboard.pbix  
├── image/  
│   └── (6 visual screenshots)  
└── data/  
    ├── (9 CSVs or just the relevant ones)  
    └── dataset_notes.md


---

## SQL Queries

All analysis is contained in [`queries/ecommerce_analysis.sql`](queries/ecommerce_analysis.sql) – five queries with inline comments:

1. **Revenue by Product Category** - top sellers and freight  
2. **Revenue by Customer State** - geographic sales concentration  
3. **Delivery Performance** - on‑time vs late rate 
4. **Late Delivery vs. Review Score** - the direct impact on customer satisfaction  
5. **Average Review Score by Product Category** - consistency across categories  

---

## Data Source

Brazilian E-Commerce Public Dataset by Olist (Kaggle).  
For details on table usage, data cleaning, and any import notes, see [`docs/dataset_notes.md`](docs/dataset_notes.md).