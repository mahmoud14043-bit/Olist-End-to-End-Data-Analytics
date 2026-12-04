--Payment & Installment KPIs
--Payment Method Mix
with cte_m as (
select
payment_type,
sum(payment_value) as value_type,
sum(sum(payment_value)) over() as total_value
from
olist.fact_payment p join olist.fact_order o on p.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
group by payment_type
),
cte_y as (
select
payment_type,
value_type,
concat(cast((value_type / total_value) * 100 as decimal(10,2)),'%') as 'Payment Method Mix'
from cte_m
)
select
*
from
cte_y
ORDER BY value_type DESC;
--Average Payment Value by Type

select
payment_type,
cast(avg(payment_value )as decimal(10,2)) as avg_payment_value
from
olist.fact_payment p join olist.fact_order o on p.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
group by payment_type
ORDER BY avg_payment_value DESC;



--Installment Adoption Rate
with cte_or as (
select
p.order_id,
max(payment_installments) as max_installments
from
olist.fact_payment p join
olist.fact_order o 
on p.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
group by p.order_id
),
cte_a as (
select
count(order_id) as total_order,

concat(
cast(count(case when max_installments > 1 then 1 end) * 1.00
/ count(order_id) * 100 as decimal(10,2)),'%')
AS installment_adoption_rate_pct
from 
cte_or
)
select * from cte_a;


--Split-Payment Rate
with cte_mu as (
select
count(distinct p.order_id) as total_order,
count(distinct case when p.payment_sequential > 1 then p.order_id end) as multi_order 
from
olist.fact_payment p
join olist.fact_order o on p.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
),
cte_re as (
select
concat(cast((multi_order * 1.00 / total_order) * 100 as decimal(10,2)),'%') as split_payment_rate_pct
from
cte_mu
)
select
*
from
cte_re;

