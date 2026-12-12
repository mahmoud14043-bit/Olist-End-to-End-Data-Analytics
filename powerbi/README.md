# Olist Brazilian E-Commerce End-to-End Analytics (SQL Server & Power BI)

##  Project Overview
An end-to-end Business Intelligence and Data Analytics project built on the **Brazilian E-Commerce Public Dataset by Olist**. The project transforms raw transactional data into a normalized **Galaxy / Star Schema** in **SQL Server** and delivers an interactive **5-page Power BI Dashboard** covering revenue performance, basket merchandising, Pareto category concentration, payment & installment behavior, and customer experience (CX) & delivery logistics.

Every KPI and analytical breakdown in Power BI was validated **1:1 against T-SQL queries** to ensure complete data integrity and metric parity.

---

##  Data Model & Relationships
The data warehouse is modeled around the central **`olist fact_order`** table connected via clean **One-to-Many (`1:*`) single-direction relationships** to dimension and detail fact tables:

* **Core Fact Table:** `olist fact_order`
* **Order-Level Detail Fact Tables (`1:*` from `fact_order`):**
  * `olist fact_order_item` (line-item pricing, freight, product, and seller keys)
  * `olist fact_payment` (payment methods, sequential splits, and installment counts)
  * `olist dim_reviews` (customer review scores and timestamps)
* **Dimension Tables (`1:*`):**
  * `dim_date` & `olist dim_customer` ➔ `olist fact_order`
  * `olist dim_category` & `olist dim_seller` ➔ `olist fact_order_item`

![Data Model Relationships](images/Relationships.png)

### Key DAX Modeling Technique
To keep the model fast and free of relationship ambiguity, bidirectional filtering was avoided at the schema level. Instead, targeted **`CROSSFILTER(..., BOTH)`** expressions were applied inside specific DAX measures (such as `Installment Adoption Rate %` and `avg review score`) to propagate filters accurately across `fact_order_item` ➔ `fact_order` ➔ `fact_payment` / `dim_reviews` while keeping baseline denominators (`[valid order]`, `[delivered order]`) unaffected.

---

## 📊 Power BI Dashboard Breakdown (5 Pages)

### 1. GMV & Revenue (`01_gmv_and_revenue.png`)
* Tracks overall Gross Merchandise Value (GMV), net product revenue, freight costs, and order volume trends across years (`2016–2018`).
* Provides high-level executive KPIs and time-series performance comparisons.

![GMV and Revenue](images/01_gmv_and_revenue.png)

---

### 2. Basket & Merchandising (`02_basket_and_merchandising.png`)
* Analyzes order basket composition, Units Per Transaction (UPT), and product-level merchandising performance.
* Evaluates how multi-item orders contribute to total revenue and shipping structure.

![Basket and Merchandising](images/02_basket_and_merchandising.png)

---

### 3. Category Mix & Pareto Analysis (`03_category_mix_pareto.png`)
* Applies the **80/20 Pareto Principle** across product categories to identify the vital few categories driving the majority of Olist's revenue.
* Ranks categories by revenue contribution and cumulative share %.

![Category Mix Pareto](images/03_category_mix_pareto.png)

---

### 4. Payments & Installments (`04_payments_and_installments.png`)
* **Headline KPIs:**
  * **Total Payment Value:** `15.74M` (`15,739,137.01`)
  * **Average Payment Value:** `153.44`
  * **Installment Adoption Rate:** `51.51%`
  * **Split-Payment Rate:** `3.05%`
  * **Total Payment Types:** `5`
* **Key Insights:**
  * **Credit Card Dominance:** Credit cards account for **`78.47%`** (`12.35M`) of total payment volume with the highest average transaction value (`163`), followed by Boleto (`17.96%`, `2.83M`).
  * **Category Financing Behavior:** High-ticket categories such as *relogios_presentes* (`67.45%` installment rate, `224.42` avg payment) and *cama_mesa_banho* (`63.34%`) rely heavily on installment plans compared to lower-ticket categories like *telefonia* (`39.95%`).

![Payments and Installments](images/04_payments_and_installments.png)

---

### 5. Retention Funnel, CX & Delivery Performance (`05_retention_funnel_cx_sellers.png`)
* **Headline KPIs:**
  * **On-Time Delivery Rate:** `91.88%` (`deliverd_date <= estimated_date`)
  * **Late Delivery Rate:** `8.11%` (`deliverd_date > estimated_date`)
  * **Order Fulfillment Rate:** `98.24%`
  * **Delivered Orders:** `96K` (`96,478`)
  * **Actual Delivery Time:** `12.50` days | **Payment Approval Time:** `1.07` hours/days
* **Key Insights:**
  * **Delivery Speed Drives Customer Satisfaction:** Comparing `On-Time Delivery Rate %`, `Late Delivery Rate %`, and `avg review score` across states demonstrates a clear inverse relationship—states with higher late delivery rates (e.g., `RN` at `10.76%`, `MS` at `11.55%`, `TO` at `12.77%`) experience noticeable drops in average review scores compared to high-punctuality states like `PR` (`95.00%` on-time, `4.21` avg review).
  * **Regional Logistics Breakdown:** Combines geographic order distribution (`delivered order by customer_city`) with a full state-level operational scorecard (`state metrics`).

![Retention Funnel CX Sellers](images/05_retention_funnel_cx_sellers.png)

---

## 🛠️ Tech Stack & Tools
* **Database & ETL:** SQL Server (T-SQL, Star/Galaxy Schema Modeling, CTEs, Window Functions, Aggregations)
* **BI & Visualization:** Power BI Desktop (DAX, `CROSSFILTER` modeling, KPI cards, Pareto & Dual-Axis Combo Charts, Geographic Maps)
* **Version Control & Documentation:** Git & GitHub

---

## 📂 Repository Structure
```text
├── images/
│   ├── Relationships.png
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
