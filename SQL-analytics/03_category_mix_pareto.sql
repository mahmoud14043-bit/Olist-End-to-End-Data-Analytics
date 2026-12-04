--(Category & Product Mix KPIs)

--Cumulative Pareto (80/20)
with cte_Product as (
select
c.category as 'category name',
sum(oi.price) as 'Category Revenue'
from
olist.dim_category c
join olist.fact_order_item oi
on c.product_id = oi.product_id
join olist.fact_order o on o.order_id = oi.order_id
where o.order_status not in ('canceled', 'unavailable')
group by c.category 
),
cte_rev as (
select
[category name],
[Category Revenue],
sum([Category Revenue]) over() as 'total sales',
concat(
cast(([Category Revenue] * 1.00/ sum([Category Revenue]) over()) * 100 as decimal(10,2))
,'%')
as [Revenue Share]

from cte_Product
)
select
[category name],
[Category Revenue],
[Revenue Share],
concat(cast(SUM([Category Revenue]) OVER(ORDER BY [Category Revenue] DESC) *1.00/ [total sales] * 100 as decimal(10,2)),'%') as '80/20'
from cte_rev
order by [Category Revenue] desc;

--Top Categories by Revenue & Review Score
WITH CategoryRevenue AS (
select 
category,
count(DISTINCT o.order_id)  AS total_orders,
cast(sum(price) as decimal(10,2)) as Categories_Revenue
from
olist.dim_category p join olist.fact_order_item oi
on p.product_id = oi.product_id join
olist.fact_order o  on o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
group by category
),
CategoryOrderReviews AS (
select DISTINCT
c.category as category_name,
oi.order_id as order_id,
r.review_id,
r.review_score
from olist.fact_order_item oi
join olist.fact_order o on oi.order_id = o.order_id
join olist.dim_category c on oi.product_id = c.product_id
join olist.dim_reviews r on r.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
),
CategoryAvgReview AS(
select
category_name,
COUNT(review_id) as rated_orders,
cast(AVG(review_score * 1.00) as decimal(10,2)) AS avg_review_score
from 
CategoryOrderReviews
GROUP BY category_name
)

select top 10
rev.category,
rev.total_orders,
rev.Categories_Revenue,
ar.rated_orders,
ar.avg_review_score
from
CategoryRevenue rev
left join CategoryAvgReview ar
on rev.category= ar.category_name
ORDER BY rev.Categories_Revenue DESC;
