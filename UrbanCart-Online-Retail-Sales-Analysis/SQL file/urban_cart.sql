public.factorders---limit with pagination
select *
from public.dimcustomers
limit 20
offset 20			---offset mean limit er sesh er por theke offset  r total dekhabe

----------totalOrder----------
select
count(distinct order_id) as total_order
from public.factorders

--- conditon(having, where, case when)
select email
from public.dimcustomers
where "city"='Dhaka'					---value name single qutation

select *
from public.dimcustomers
where email ilike('%gmail%') and city in ('Dhaka','Khulna') and Gender='Male'

---aggregation(sum,max,min,count,average)
select
count(*) as total			---as likhe jeta likhbo seta oi calculate er name jake aliasin
from public.dimcustomers

select
city,
gender,
count(customer_id) as total_gender
from public.dimcustomers
group by 1,2

delete from public.dimcustomers
where customer_id = 'customer_id'

select * from public.dimcustomers
select * from public.dimproducts
select * from public.factorderitems
select * from public.factorders
select * from public.factpayment

---data type change
select 
avg(unit_price::numeric) as average_price   --data type change r jonno :: dite hoy
from public.dimproducts

-
-- case when diye new column create hoy
select 
city,
count(case when gender = 'Male' then customer_id else null end) as male,  
count(case when gender = 'Female' then customer_id else null end) as female
from public.dimcustomers
group by 1
order by 1 desc 		--akhane order by r por desc asc hbe and order by hbe kon column onujayi ta dite hbe

--

select 
product_name,
category,
unit_price,
case
when unit_price > '500' then 'hvp'
when unit_price > '200' then 'mvp'
else 'lvp'
end as price_category
from public.dimproducts

--------------SUB QUERY------------------

--a list of category whose unit price is higher than avg price
select 
product_name,
category,
unit_price,
case
when unit_price::numeric > (select 
avg(unit_price::numeric) as average_price
from public.dimproducts) then 'hvp'
else 'lvp'
end as price_category
from public.dimproducts


--- a list of product whose qty is higher than avg qty
select
product_id,
quantity,
case
when quantity::numeric > (select
avg(quantity::numeric) as avg_qty
from public.factorderitems) then 'hvp'
else 'lvp'
end as avg_product
from public.factorderitems

------------CTE (common table expression)---------------
with pricing_ct as
(
select 
product_name,
category,
unit_price,
case
when unit_price::numeric > (select 
avg(unit_price::numeric) as average_price
from public.dimproducts) then 'hvp'
else 'lvp'
end as price_category,
stock
from public.dimproducts
)
select
category,
"price_category",
count(*) as product_total_category
from "pricing_ct"
group by 1,2

----------------------JOIN----------------------
---monthly report orderdate|order_id|customer_name|order_value|total_sku|quantity|payment_method
select
order_date::date as "order_date",
fo.order_id as "order_id",
full_name as "customer_name",
sum (unit_price::numeric*quantity::numeric) as "order_value",
count(distinct p.product_id) as "total_sku",
sum(quantity::numeric) as "total_qty",
fp.method as "payment_method"
from public.dimcustomers as c
join public.factorders as fo on c.customer_id=fo.customer_id
join public.factorderitems as foi on fo.order_id::numeric=foi.order_id::numeric
join public.dimproducts as p on foi.product_id::numeric=foi.product_id::numeric
join public.factpayment as  fp on fo.order_id=fp.order_id
group by 1,2,3,7
order by 1,2

---found day wise average value
with day_base as
(
select
order_date::date as "order_date",
fo.order_id as "order_id",
full_name as "customer_name",
sum (unit_price::numeric*quantity::numeric) as "order_value",
count(distinct p.product_id) as "total_sku",
sum(quantity::numeric) as "total_qty",
fp.method as "payment_method"
from public.dimcustomers as c
join public.factorders as fo on c.customer_id=fo.customer_id
join public.factorderitems as foi on fo.order_id::numeric=foi.order_id::numeric
join public.dimproducts as p on foi.product_id::numeric=foi.product_id::numeric
join public.factpayment as  fp on fo.order_id=fp.order_id
group by 1,2,3,7
order by 1,2
)
select
"order_date",
count(distinct "order_id"),
sum("order_value")
from "day_base"
group by 1

-------------------------------------------

with day_base as
(
select
order_date::date as "order_date",
fo.order_id as "order_id",
full_name as "customer_name",
sum (unit_price::numeric*quantity::numeric) as "order_value",
count(distinct p.product_id) as "total_sku",
sum(quantity::numeric) as "total_qty",
fp.method as "payment_method"
from public.dimcustomers as c
join public.factorders as fo on c.customer_id=fo.customer_id
join public.factorderitems as foi on fo.order_id::numeric=foi.order_id::numeric
join public.dimproducts as p on foi.product_id::numeric=foi.product_id::numeric
join public.factpayment as  fp on fo.order_id=fp.order_id
group by 1,2,3,7
order by 1,2
),
day_data as
(select
"order_date",
count(distinct "order_id") as total_order,
sum("order_value") as total_value
from "day_base"
group by 1)
select
"order_date",
round(total_value::numeric/total_order) as AOV
from day_data


---------------COHORT ANALYSIS-----------customer vehaviour analysis

--give me a  list of cus who order in sept and dec
with september_order as
(select distinct customer_id
from public.factorders
where "order_date"::date>='2025-09-01'
and "order_date" >'2025-09-30'),
december_order as
(select distinct customer_id
from public.factorders
where "order_date"::date>='2025-10-01'
and "order_date" >'2025-10-31')
select
sep.customer_id as sep_cus,
dec.customer_id as dec_cus
from september_order as sep
left join december_order as dec on sep.customer_id=dec.customer_id
where dec.customer_id is null

------------product- affinity-----------------

select
fo1.product_id,
fo2.product_id,
count(fo1.order_id)
from public.factorderitems as fo1
join public.factorderitems as fo2 on fo1.product_id<fo2.product_id
group by 1,2
---------------------------ASSIGNMENT START___________________________________________________________________
----QUESTIONS 1:
select	---Tootal Order COunt------
count(distinct order_id) as total_order
from public.factorders
.
.
.
----#QUESTION-2: Which cities generate the highest number of orders & revenue?
with highest_order as
(select 		
c.city,
sum(unit_price::numeric*quantity::numeric) as total_revenue,
count(distinct foi.order_id) as total_order
from public.dimcustomers as c
join public.factorders as fo on c.customer_id=fo.customer_id
join public.factorderitems as foi on fo.order_id::numeric=foi.order_id::numeric
join public.dimproducts as p on foi.product_id::numeric=p.product_id::numeric
group by 1)
select
*
from highest_order
order by total_order desc, total_revenue desc
limit 2

----QUESTIONS-3: What percent of total customers uses gmail?
select
count(customer_id) as total_customer,
sum(case when email ilike '%@gmail.com' then 1 else 0 end) * 100 / count(customer_id) || '%' as gmail_percent
from public.dimcustomers

----QUESTIONS-4:What is the monthly trend of total orders over time?
select
to_char(order_date::date, 'Month') as order_month,
count(distinct order_id) as total_order
from public.factorders
group by 1
order by 2

----QUESTIONS-6: What is the total revenue generated by UrbanCart?
select 
sum(unit_price::numeric*quantity::numeric) as total_revenue
from public.dimproducts as p
join public.factorderitems as foi on p.product_id=foi.product_id

-----QUESTIONS-7: Which product categories contribute the most to total revenue? 
select
p.category,
sum(p.unit_price::numeric*foi.quantity::numeric) as total_revenue
from public.dimproducts as p
join public.factorderitems as foi on p.product_id=foi.product_id
group by 1
order by 2 desc

----QUESTIONS-8: Which individual products generate the highest revenue?

select
p.product_id,
p.product_name,
sum(p.unit_price::numeric*foi.quantity::numeric) as total_revenue
from public.dimproducts as p
join public.factorderitems as foi on p.product_id=foi.product_id
group by 1,2
order by 3 desc
limit 10

----QUESTIONS-9: What is the average order value (AOV) and Average Basket Size?

with order_value as
(select
foi.order_id,
sum(p.unit_price::numeric*foi.quantity::numeric) as total_value,
sum(foi.quantity::numeric) as total_items
from public.dimproducts as p
join public.factorderitems as foi on p.product_id=foi.product_id
group by 1)
select
round(avg(total_value),2) as aov,
round(avg(total_items),2) as aov_basket_size
from order_value

----QUESTIONS-10: Which products are at risk of stock-out due to high sales volume and low inventory?
----#######BUJHINAI

select
p.product_id,
p.product_name,
sum(foi.quantity::numeric) as total_sold,
round(p.stock::numeric/nullif(sum(foi.quantity::numeric),0),2) as stock_to_sales_ratio,
p.stock
from public.dimproducts as p
join public.factorderitems as foi on p.product_id=foi.product_id
group by 1,2,5
order by 4 asc
limit 10

----QUESTIONS-11: Which customers contribute the highest total revenue?


select
c.customer_id,
c.full_name,
sum(p.unit_price::numeric*foi.quantity::numeric) as total_revenue
from public.dimcustomers as c
join public.factorders as fo on c.customer_id=fo.customer_id
join public.factorderitems as foi on fo.order_id::numeric=foi.order_id::numeric
join public.dimproducts as p on foi.product_id::numeric=p.product_id::numeric
group by 1,2
order by 3 desc
limit 10


----QUESTIONS-12: Generate a list of cancellation rate by city; also the cancellation rate for customers.
with city_cancelled as
(select
c.city,
count(distinct fo.order_id) as total_order_by_city,
count(distinct case when fo.status ilike 'cancelled' then fo.order_id end) as city_cancelled_order
from public.dimcustomers as c
join public.factorders as fo on c.customer_id=fo.customer_id
group by 1),
customer_cancelled as
(
select
c.customer_id,
c.full_name,
c.city,
count(distinct fo.order_id) as total_order_by_customer,
count(distinct case when fo.status ilike 'cancelled' then fo.order_id end) as customer_cancelled_order
from public.dimcustomers as c
join public.factorders as fo on c.customer_id = fo.customer_id
group by 1,2,3
)
select
cu.customer_id,
cu.full_name,
cu.customer_cancelled_order,
cu.customer_cancelled_order*100/ cu.total_order_by_customer || '%' as customer_cancel_rate,
cu.city,
ci.total_order_by_city,
ci.city_cancelled_order,
ci.city_cancelled_order*100/ci.total_order_by_city || '%' as city_cancelled_rate
from customer_cancelled as cu
join city_cancelled as ci on cu.city = ci.city
order by 7 desc, 8 desc

--------------CUstomer wise

with customer_cancelled as (
select
c.customer_id,
c.full_name,
count(distinct fo.order_id) as total_order_by_customer,
count(distinct case when fo.status ilike 'cancelled' then fo.order_id end) as cancelled_order
from public.dimcustomers as c
join public.factorders as fo on c.customer_id = fo.customer_id
group by 1,2
)
select
customer_id,
full_name,
total_order_by_customer,
cancelled_order,
round(cancelled_order * 100/total_order_by_customer, 2) || '%' as cancelled_rate
from customer_cancelled
order by cancelled_order * 100./total_order_by_customer desc

===============================


-----QUESTIONS-13:Do male and female customers show different purchasing patterns by category?






















14. How does customer purchasing behavior change over time since account creation?
15. Generate a list of customers who ordered in October but didn’t order in December.
16. Generate a list of customers who ordered both in October & December.
17. Which payment methods are used most frequently?
18. Is there any relationship between payment method and order status?
19.Do certain cities prefer specific payment methods?
20. Are higher-value orders associated with specific payment methods?
21. What is the average number of items per order by payment method?
22.Create a list to show the difference between the category average price and
product’s price for all the products.
23. Which product pairs are most frequently purchased together in the same order?
24. Which product pairs generate the highest total revenue when sold together?
25. Generate a daily report containing the columns Date, Total Orders, Total Items,
Completed Orders, Cancelled Orders, Total Revenue