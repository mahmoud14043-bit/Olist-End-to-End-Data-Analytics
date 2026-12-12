# Olist E-Commerce — SQL Server Data Modeling & Analytical Queries

## 📌 Overview
This directory contains the **T-SQL scripts** used to transform the raw Brazilian E-Commerce dataset (Olist) into a clean **Star Schema** in **SQL Server** and compute all core business KPIs across Revenue, Merchandising, Pareto Category Concentration, Payments, and Delivery Logistics.

These queries serve as the **single source of truth** used to validate every Power BI DAX measure **1:1**.

---

## 🏗️ Database Architecture (`olist` Schema)
The raw CSV tables are cleaned, deduplicated, and loaded into a structured **Star Schema** centered around `fact_order`:

* **Central Fact Table:**
  * `olist.fact_order`: Order lifecycle timestamps (`purchase_date`, `approved_date`, `deliverd_carrier_date`, `deliverd_date`, `estimated_date`), `order_status`, and `customer_id`.
* **Order-Level Detail Tables (`1:*` from `fact_order`):**
  * `olist.fact_order_item`: Line-item level `price`, `freight`, `product_id`, `seller_id`, and `shipping_limit_date`.
  * `olist.fact_payment`: Payment sequential splits, `payment_type`, `payment_installments`, and `payment_value`.
  * `olist.dim_reviews`: Customer `review_score` (1–5) and review timestamps.
* **Dimension Tables:**
  * `olist.dim_customer`: Customer unique IDs, zip codes, cities, and states.
  * `olist.dim_category`: Product IDs mapped to standardized category names.
  * `olist.dim_seller`: Seller IDs, zip codes, cities, and states.
  * `olist.dim_date`: Calendar dimension (`Date`, `day`, `month`, `month name`, `year`).

---

## 🔍 Analytical Modules & Key Business Logic

### 1. GMV, Revenue & Order Status Filtering
* Excludes non-completed orders (`order_status NOT IN ('canceled', 'unavailable')`) for valid revenue and operational metrics.
* Separates **GMV** (product price + freight), **Net Product Revenue**, and **Freight Revenue** across annual and monthly cohorts (`2016–2018`).

### 2. Basket & Merchandising Metrics
* **AOV (Average Order Value):** Total order value (including and excluding freight) per valid order.
* **UPT (Units Per Transaction):** Average number of items per order (`COUNT(order_item_id) / COUNT(DISTINCT order_id)`).
* **ASP (Average Selling Price):** Average unit price across product categories.
* **High-Freight Ratio:** Share of line items or orders where freight cost represents a disproportionately high percentage of item price.

### 3. Category Mix & Pareto Analysis (80/20 Rule)
* Uses **Common Table Expressions (CTEs)** and **Window Functions** (`SUM(...) OVER (ORDER BY revenue DESC)`) to calculate each category's revenue share and cumulative percentage, isolating the top categories driving 80% of total revenue.

### 4. Payments & Installment Behavior
* **Total & Average Payment Value:** Aggregates `payment_value` (`15.74M` total, `153.44` average) across the 5 payment methods (`credit_card`, `boleto`, `voucher`, `debit_card`, `not_defined`).
* **Installment Adoption Rate % (`51.51%`):** Percentage of valid orders paid using `payment_installments > 1`.
* **Split-Payment Rate % (`3.05%`):** Percentage of valid orders settled using multiple sequential payment records (`payment_sequential > 1`).

### 5. Delivery Logistics & Customer Experience (CX)
* **Order Fulfillment Rate (`98.24%`):** Share of total orders successfully fulfilled (`NOT IN ('canceled', 'unavailable')`).
* **On-Time Delivery Rate (`91.88%`):** Delivered orders arriving on or before the estimated date (`deliverd_date <= estimated_date`).
* **Late Delivery Rate (`8.11%`):** Delivered orders arriving after the estimated date (`deliverd_date > estimated_date`).
* **Cycle Time Metrics:** Average **Actual Delivery Time** (`12.50` days from purchase to delivery) and **Payment Approval Time** (`1.07`).
* **CX Impact by State:** Joins delivery punctuality metrics with `dim_reviews` by `customer_state` to quantify how late deliveries depress average review scores.

---

## 🛠️ T-SQL Features Used
* **CTEs & Subqueries** for multi-step KPI aggregations without row-multiplication traps (preventing fan-out between `fact_order_item` and `fact_payment`).
* **Window Functions** (`SUM() OVER`, `RANK()`, cumulative share calculations) for Pareto analysis.
* **Conditional Aggregations** (`CASE WHEN`, `COUNT(DISTINCT ...)`) for rate and ratio metrics.
* **Date & Time Functions** (`DATEDIFF`, date casting) for delivery lead times and approval intervals.

---

## ▶️ How to Run
1. Execute the DDL & ETL scripts in **SQL Server Management Studio (SSMS)** to create the `olist` schema and populate the fact/dimension tables.
2. Run the analytical validation scripts to inspect KPI outputs and cross-verify against the Power BI report in [`../powerbi/`](../powerbi/).
