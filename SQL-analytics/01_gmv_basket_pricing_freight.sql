--1: GMV = gross merchandise value

--Net Product Revenue

select

oi.order_id,

sum(price) as Revenue

from olist.fact_order_item oi join olist.fact_order o

on oi.order_id = o.order_id

where o.order_status not in('canceled', 'unavailable')

group by oi.order_id 

order by sum(price) desc;

--Total Freight Revenue and GMV

with cte_rev_pr as

(

select

oi.order_id,

sum(freight) as freight_Revenue,

sum(price) + sum(freight) as GMV

from olist.fact_order_item oi join

olist.fact_order o on oi.order_id = o.order_id

where o.order_status not in('canceled', 'unavailable')

group by oi.order_id 


),

cte_p as(

select

order_id,

freight_Revenue,

GMV,

CONCAT(CAST(

CAST(freight_Revenue AS DECIMAL(18, 4))

/ NULLIF(CAST(GMV AS DECIMAL(18, 4)), 0) * 100 AS DECIMAL(10, 2)),'%') AS freight_Revenue_to_gmv

from cte_rev_pr

)

select

*

from

cte_p;



--Total Valid Orders

select

count(distinct order_id) as valid_order

from olist.fact_order

where order_status not in ('canceled', 'unavailable');



--Total Units Sold

select

count(*) as Total_Units_Sold

from olist.fact_order_item oi join olist.fact_order o

on oi.order_id = o.order_id

where order_status not in ('canceled', 'unavailable');

--MoM

WITH MonthlySales AS

(

select

month(purchase_date) as sales_month,

year(purchase_date) as sales_year,

sum(price) as current_sale

from olist.fact_order_item oi join olist.fact_order o

on oi.order_id = o.order_id

WHERE TRIM(o.order_status) NOT IN ('canceled', 'unavailable')

AND o.purchase_date IS NOT NULL

group by month(purchase_date) , year(purchase_date)

),

MonthlySalesprev as (

select

sales_year,

sales_month,

current_sale,

lag(current_sale) over(order by sales_year, sales_month) as PreMonthSales

from

MonthlySales

)

select

sales_year,

sales_month,

current_sale,

PreMonthSales,

cast(

(current_sale - PreMonthSales) * 1.00 /NULLIF((PreMonthSales),0) * 100

as decimal(10,2)) as MoM_Percentage

from

MonthlySalesprev

ORDER BY sales_year, sales_month;
