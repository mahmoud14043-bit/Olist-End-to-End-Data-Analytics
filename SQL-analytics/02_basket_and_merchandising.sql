--Basket & Merchandising KPIs
--AOV
with cte_aov as (
SELECT
sum(oi.price + oi.freight) as total_gmv,
COUNT(distinct  o.order_id) as valid_order
FROM
olist.fact_order_item oi join
olist.fact_order o on oi.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
),
cte_aov2 as (
select
CAST((total_gmv / valid_order)AS DECIMAL(10,2)) as AOV
from
cte_aov
)
select
*
from cte_aov2;



--AOV WITHOUT freight
with cte_aovWITHF as (
SELECT
sum(oi.price) as total_gmv,
COUNT(distinct case 
when o.order_status not in  ('canceled', 'unavailable')
then o.order_id
end) as valid_order
FROM
olist.fact_order_item oi join
olist.fact_order o on oi.order_id = o.order_id
WHERE TRIM(o.order_status) NOT IN ('canceled', 'unavailable')
),
cte_aovW2 as (
select
CAST((total_gmv / valid_order)AS DECIMAL(10,2)) as AOV_without_freight
from
cte_aovWITHF
)
select
*
from cte_aovW2;


--UPT - Units Per Transaction
with cte_upt as(
select
count(oi.order_item_id) as total_unit_Sold ,
count(distinct o.order_id) as valid_order
from
olist.fact_order_item oi join
olist.fact_order o on o.order_id = oi.order_id
where o.order_status not in ('canceled', 'unavailable')
),
c_upt as (
select
cast((total_unit_Sold * 1.00/ valid_order) as decimal(10,2))  as  UPT
from cte_upt
)
select * from c_upt;

--ASP - Average Selling Price
select
cast((sum(price) / count(*)) as decimal(10,2)) as 'Average Selling Price'
from
olist.fact_order_item oi join olist.fact_order o
on oi.order_id = o .order_id
where order_status not in ('canceled', 'unavailable');
--High-Freight Ratio %
select
concat(
cast((count(case when freight > price then 1 end)*1.00  
/ count(*))*100 as decimal(10,2))
,'%') as high_freight_ratio_pct
from
olist.fact_order_item oi join olist.fact_order o on oi.order_id = o.order_id
where order_status not in ('canceled', 'unavailable');

--Cancellation & Unavailability Rate %
with cte_c_u_r as (
select
count(distinct order_id) as 'total order',
count(distinct case
when order_status in ('canceled', 'unavailable') then order_id
end
) as 'non valid order'
from
olist.fact_order
),
cte_r as (
select 
concat(cast(([non valid order] * 1.00 / [total order] )*100 as decimal(10,2)),'%') as 'Cancellation & Unavailability Rate '
from cte_c_u_r
)
select
*
from
cte_r;
