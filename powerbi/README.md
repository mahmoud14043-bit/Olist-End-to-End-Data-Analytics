# Olist Brazilian E-Commerce End-to-End Analytics (SQL Server & Power BI)

## Project Overview
An end-to-end Business Intelligence and Data Analytics project built on the **Brazilian E-Commerce Public Dataset by Olist**. The project transforms raw transactional data into a normalized **Galaxy / Star Schema** in **SQL Server** and delivers an interactive **5-page Power BI Dashboard** covering revenue performance, basket merchandising, Pareto category concentration, payment & installment behavior, and customer experience (CX) & delivery logistics.

Every KPI and analytical breakdown in Power BI was validated **1:1 against T-SQL queries** to ensure complete data integrity and metric parity.

---

## Data Model & DAX Architecture
The analytical model is built around the central **`olist fact_order`** table connected via clean **One-to-Many (`1:*`) single-direction relationships** to dimension and detail fact tables:

* **Core Fact Table:** `olist fact_order`
* **Order-Level Detail Fact Tables (`1:*` from `fact_order`):**
  * `olist fact_order_item` (line-item pricing, freight, product, and seller keys)
  * `olist fact_payment` (payment methods, sequential splits, and installment counts)
  * `olist dim_reviews` (customer review scores and timestamps)
* **Dimension Tables (`1:*`):**
  * `dim_date` & `olist dim_customer` ➔ `olist fact_order`
  * `olist dim_category` & `olist dim_seller` ➔ `olist fact_order_item`
* **Targeted Filter Propagation:** Bidirectional filtering was avoided at the schema level to maintain model performance and prevent ambiguity; targeted **`CROSSFILTER(..., BOTH)`** expressions were applied inside specific DAX measures (such as `Installment Adoption Rate %` and `avg review score`) while keeping baseline order denominators (`[valid order]`, `[delivered order]`) unaffected.

---

## Power BI Dashboard Breakdown (5 Pages)

### 1. GMV & Revenue
* **Headline KPIs:**
  * **GMV:** `15.75M`
  * **Net Product Revenue:** `13.49M`
  * **Total Freight:** `2.25M` (`14.30%` of GMV)
  * **Total Units Sold:** `113K` | **Valid Orders:** `98K`
* **Key Insights:**
  * Tracks monthly growth (`MoM`) alongside net product revenue and order volume trends across `2016–2018`.
  * Maps geographic distribution of total freight, net product revenue, and GMV across Brazil using latitude/longitude coordinates (`lat_avg` and `lng_avg`).

![GMV and Revenue](images/01_gmv_and_revenue.png)

---

### 2. Basket & Merchandising
* **Headline KPIs:**
  * **AOV:** `160.34` (`137.41` without freight)
  * **Average Selling Price (ASP):** `119.79`
  * **Units Per Transaction (UPT):** `1.15`
  * **Cancel & Unavailable Rate:** `1.24%` | **High-Freight Ratio:** `3.66%`
* **Key Insights:**
  * **Pricing & Basket Outliers:** The `pcs` category stands out as a major high-ticket outlier with an ASP of `1.1K` and AOV of `1.29K`—roughly 8x–9x the overall average.
  * Highlights high-freight orders (`3.66%`) and category-level price/order-value leaders to guide merchandising and shipping rules.

![Basket and Merchandising](images/02_basket_and_merchandising.png)

---

### 3. Category Mix & Pareto Analysis
* **Headline KPIs:**
  * **Total Categories:** `74`
  * **Average Review Score:** `4.12`
  * **Total Net Product Revenue:** `13,494,400.74`
* **Key Insights:**
  * **Pareto 80/20 Concentration:** Applying cumulative revenue share analysis shows that **17 out of 74 categories (~23%)** generate roughly **80% (`79.68%`)** of net product revenue (`10,751,764.71`).
  * Top revenue contributors include `beleza_saude` (`9.31%`), `relogios_presentes` (`8.88%`), and `cama_mesa_banho` (`7.68%`), while high-rated niche categories appear in the top 10 average review score chart.

![Category Mix Pareto](images/03_category_mix_pareto.png)

---

### 4. Payments & Installments
* **Headline KPIs:**
  * **Total Payment Value:** `15.74M` (`15,739,137.01`)
  * **Average Payment Value:** `153.44`
  * **Installment Adoption Rate:** `51.51%`
  * **Split-Payment Rate:** `3.05%`
  * **Total Payment Types:** `5`
* **Key Insights:**
  * **Credit Card Dominance:** Credit cards account for **`78.47%`** (`12.35M`) of total payment value with an average payment of `163`, followed by Boleto (`17.96%`, `2.83M`).
  * **Category Financing Behavior:** Higher-ticket categories such as `relogios_presentes` (`67.45%` installment rate, `224.42` avg payment) and `cama_mesa_banho` (`63.34%`) rely more heavily on installments than categories like `telefonia` (`39.95%`).

![Payments and Installments](images/04_payments_and_installments.png)

---

### 5. Retention Funnel, CX & Delivery Performance
* **Headline KPIs:**
  * **On-Time Delivery Rate:** `91.88%`
  * **Late Delivery Rate:** `8.11%`
  * **Order Fulfillment Rate:** `98.24%`
  * **Delivered Orders:** `96K` (`96,478`)
  * **Actual Delivery Time:** `12.50` days | **Payment Approval Time:** `1.07`
* **Key Insights:**
  * **Punctuality & Review Correlation:** Comparing `On-Time Delivery Rate %`, `Late Delivery Rate %`, and `avg review score` across states highlights how delivery delays weigh on customer ratings—such as in `RN` (`10.76%` late), `MS` (`11.55%` late), and `TO` (`12.77%` late) versus high-punctuality states like `PR` (`95.00%` on-time, `4.21` avg review).
  * Combines coordinate-based order mapping (`delivered order by lat_avg and lng_avg`) with a detailed state-level operational scorecard (`state metrics`).

![Retention Funnel CX Sellers](images/05_retention_funnel_cx_sellers.png)

---

## Tech Stack & Tools
* **Database & ETL:** SQL Server (T-SQL, Star Schema Modeling, CTEs, Window Functions, Aggregations)
* **BI & Visualization:** Power BI Desktop (DAX, `CROSSFILTER` modeling, KPI cards, Pareto & Dual-Axis Combo Charts, Geographic Maps)
* **Version Control & Documentation:** Git & GitHub

---

## Repository Structure
```text
├── images/
│   ├── 01_gmv_and_revenue.png
│   ├── 02_basket_and_merchandising.png
│   ├── 03_category_mix_pareto.png
│   ├── 04_payments_and_installments.png
│   └── 05_retention_funnel_cx_sellers.png
├── sql/
│   └── olist_analytical_queries.sql
├── powerbi/
│   └── olist.pbix
└── README.md
