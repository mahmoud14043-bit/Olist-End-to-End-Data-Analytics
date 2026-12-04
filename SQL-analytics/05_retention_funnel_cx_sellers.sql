--Retention, Funnel & CX KPIs
--Order Fulfillment / Delivery Rate
select
cast(
count(
case when order_status = 'delivered'  then 1 end
)*1.00 / count(*)  * 100 as decimal(10,2)) as 'Order Fulfillment'
from 
olist.fact_order;
--Order Lifecycle Funnel
with FunnelBase as (
select
count(*) as purchased_orders,
count(approved_date) as approved_orders,
count(deliverd_carrier_date) as shipped_to_carrier_orders,
count(case when order_status = 'delivered' and deliverd_date is not null then 1 end)
as delivered_orders
from
olist.fact_order
)
SELECT
    '1. Purchased' AS funnel_stage,
    purchased_orders AS orders_count,
    CAST(100.00 AS DECIMAL(10, 2)) AS conversion_pct,
    CAST(0.00 AS DECIMAL(10, 2)) AS drop_off_pct
FROM FunnelBase
UNION ALL
SELECT
    '2. Payment Approved',
    approved_orders,
    CAST(approved_orders * 100.0 / NULLIF(purchased_orders, 0) AS DECIMAL(10, 2)),
    CAST((purchased_orders - approved_orders) * 100.0 / NULLIF(purchased_orders, 0) AS DECIMAL(10, 2))
FROM FunnelBase
UNION ALL
select
'3. Handed to Carrier',
shipped_to_carrier_orders,
cast(shipped_to_carrier_orders * 100.0 / purchased_orders as decimal(10,2)),
cast((approved_orders - shipped_to_carrier_orders) * 100.0 / approved_orders as decimal(10,2)) 
FROM FunnelBase
UNION ALL
SELECT
'4. Delivered to Customer',
delivered_orders,
cast(delivered_orders * 100.0 / purchased_orders as decimal(10,2)),
cast((shipped_to_carrier_orders - delivered_orders) * 100.0 / shipped_to_carrier_orders as decimal(10,2))
from FunnelBase;
--Payment Approval Time)
select
cast(avg(DATEDIFF(MINUTE,purchase_date, approved_date)/ 1440.0) as decimal(10,2)) as 'Payment Approval Time'
from
olist.fact_order
where approved_date is not null and purchase_date is not null;
--Actual Delivery Time - Days
select
cast(avg(DATEDIFF(day,purchase_date, deliverd_date)*1.00) as decimal(10,2)) as 'Actual Delivery Time '
from
olist.fact_order
where  deliverd_date is not null;
--On-Time Delivery Rate
select
cast(
count(
case when deliverd_date <= estimated_date then 1
end
) *1.00 / count(*) * 100 as decimal(10,2)) as 'On-Time Delivery Rate'
from
olist.fact_order
WHERE order_status = 'delivered' AND deliverd_date IS NOT NULL;
--CSAT / Avg Review Score
with cte_re as (
select DISTINCT
r.order_id,
r.review_id,
cast(r.review_score as decimal(10,2)) as review_score
from
olist.dim_reviews r join
olist.fact_order o on r.order_id = o.order_id
where o.order_status not in ('canceled', 'unavailable')
),
c as (
select
order_id,
review_score,
case 
when review_score >= 4 then 'High Performance'
when review_score = 3 then 'Mid Performance'
else 'Low Performance' 
end as performance_tier
from cte_re
)
select
performance_tier,
count(*) as orders_count,
cast(
count(*) * 1.00/ sum(count(*)) over() * 100
 as decimal(10,2))as share_pct,
 (SELECT CAST(AVG(review_score) AS DECIMAL(10, 2)) FROM cte_re) AS overall_csat_avg
from
c
GROUP BY performance_tier
ORDER BY orders_count DESC;



--Review Comment Rate
select
cast(
count(
case when review_comment_message <> 'N/A' 
AND TRIM(review_comment_message) <> ''  
THEN 1
END )*1.00/
count (*) * 100 as decimal(10,2)) 
as 'Review Comment Rate',

avg(case when review_comment_message <> 'N/A' AND review_comment_message is not null then review_score * 1.00 end) as 'review with commint',
avg(case when review_comment_message = 'N/A' or review_comment_message is  null then review_score * 1.00 end) as 'review without commint'
from
olist.dim_reviews r
join olist.fact_order o on r.order_id = o.order_id 
where o.order_status not in ('canceled', 'unavailable');
--Seller Geographic Concentration
select
s.state,
s.seller_city,
sum(oi.price) as total_sale_by_city,
sum(sum(oi.price)) over() as total_sale
from
olist.dim_seller s join
olist.fact_order_item oi 
on s.seller_id = oi.seller_id
join olist.fact_order o on o.order_id = oi.order_id
where o.order_status not in ('canceled', 'unavailable')
group by s.state , s.seller_city
ORDER BY total_sale_by_city DESC;


