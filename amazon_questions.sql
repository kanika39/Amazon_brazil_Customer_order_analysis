-- ANALYSIS I

/* 
1. To simplify its financial reports, Amazon India needs to standardize payment values. 
Round the average payment values to integer (no decimal) for each payment type and display the results sorted in ascending order.
*/
select
	payment_type,
	round(avg(payment_value)) rounded_avg_payment
from 
	payments
group by 
	payment_type
order by 
	2;

/*
2. To refine its payment strategy, Amazon India wants to know the distribution of orders by payment type. 
Calculate the percentage of total orders for each payment type, rounded to one decimal place, and display them in descending order
*/
SELECT 
	payment_type,
	round(count(*) *100.0 /(select count(*) from payments),1) as percentage_orders
FROM 
	payments
group by 
	1
order by 
	2 desc;

/*
3. Amazon India seeks to create targeted promotions for products within specific price ranges. 
Identify all products priced between 100 and 500 BRL that contain the word 'Smart' in their name. 
Display these products, sorted by price in descending order.
*/
select
	p.product_id,
	ot.price
from 
	product p
join 
	order_items ot
on 
	p.product_id = ot.product_id
where 
	(ot.price between 100 and 500 ) 
	and (upper(p.product_category_name) like '%SMART%')
group by 1,2
order by 
	2 desc;

/*
4. To identify seasonal sales patterns, Amazon India needs to focus on the most successful months. 
Determine the top 3 months with the highest total sales value, rounded to the nearest integer.
*/
select 
	to_char(o.order_purchase_timestamp, 'Month') as month,
	round(sum(oi.price)) as total_sales
from orders o
join order_items oi
on o.order_id = oi.order_id
group by 1
order by 2 desc
limit 3;

/*
5.Amazon India is interested in product categories with significant price variations. 
Find categories where the difference between the maximum and minimum product prices is greater than 500 BRL.
*/

select
	p.product_category_name,
	(max(oi.price)-min(oi.price)) as price_difference
from product p
join order_items oi
on p.product_id = oi.product_id
group by p.product_category_name
having (max(oi.price) - min(oi.price)) > 500
order by price_difference desc

/*
6. To enhance the customer experience, Amazon India wants to find which payment types have the most consistent transaction amounts. 
Identify the payment types with the least variance in transaction amounts, sorting by the smallest standard deviation first.
*/
select 
	payment_type,
	round(STDDEV_POP(payment_value),2) std_deviation
from payments
group by 1
order by 2

/*
7. Amazon India wants to identify products that may have incomplete name in order to fix it from their end. 
Retrieve the list of products where the product category name is missing or contains only a single character.
*/
select 
	product_id, 
	product_category_name 
from product 
where product_category_name like '_' or product_category_name is null 
order by product_category_name NULLS LAST;


-- ANALYSIS II

/*
1.Amazon India wants to understand which payment types are most popular across different order value segments (e.g., low, medium, high). 
Segment order values into three ranges: orders less than 200 BRL, between 200 and 1000 BRL, and over 1000 BRL. 
Calculate the count of each payment type within these ranges and display the results in descending order of count
*/

select 
		case
			when payment_value < 200 then 'low'
			when payment_value between 200 and 1000 then 'medium'
			when payment_value > 1000 then 'high'
		end as order_value_segment,
		payment_type,
		count(order_id) count
from payments
group by 1,2
order by 3 desc

/*
2. Amazon India wants to analyse the price range and average price for each product category. 
Calculate the minimum, maximum, and average price for each category, and list them in descending order by the average price.
*/
select
	product_category_name,
	min(oi.price) min_price,
	max(oi.price) max_price,
	round(avg(oi.price),1) avg_price
from product p
join (
	select product_id,price
	from order_items
) as oi
on p.product_id = oi.product_id
group by 1
order by 4 desc

/*
3. Amazon India wants to identify the customers who have placed multiple orders over time.
Find all customers with more than one order, and display their customer unique IDs along with the total number of orders they have placed.
*/
select
	c.customer_unique_id,
	count(o.order_id) total_orders
from customers c
join orders o
on c.customer_id = o.customer_id
group by 1
having count(o.customer_id)>1

/*
4.Amazon India wants to categorize customers into different types ('New – order qty. = 1' ;  'Returning' –order qty. 2 to 4;  'Loyal' – order qty. >4) based on their purchase history. 
Use a temporary table to define these categories and join it with the customers table to update and display the customer types.
*/
with cte as(
	select
		a.customer_id,
		case 
			when a.total_order = 1 then 'New'
			when a.total_order between 2 and 4 then 'Returning'
			WHEN a.total_order > 4 THEN 'Loyal'
		end as customer_type
	from (
		select 
			customer_id,
			count(order_id) as total_order 
		from orders 
		group by 1
	) a
)
select 
	c.customer_unique_id,
	cte.customer_type
from customers c
join cte
on c.customer_id = cte.customer_id

/*
5. Amazon India wants to know which product categories generate the most revenue.
Use joins between the tables to calculate the total revenue for each product category. Display the top 5 categories.
*/
select
	p.product_category_name,
	round(sum(oi.price)) total_revenue
from product p
join order_items oi
on p.product_id = oi.product_id
group by 1
order by 2 desc
limit 5


-- ANALYSIS III

/*
1.The marketing team wants to compare the total sales between different seasons. 
Use a subquery to calculate total sales for each season (Spring, Summer, Autumn, Winter) based on order purchase dates, and display the results. 
Spring is in the months of March, April and May. Summer is from June to August and Autumn is between September and November and rest months are Winter. 
*/
select
	case 
		when month_no in (3,4,5) then 'Spring'
		when month_no in (6,7,8) then 'Summer'
		when month_no in (9,10,11) then 'Autumn'
		else 'Winter'
	end as season,
	round(sum(oi.price)) total_sales
from (
	select 
		order_id,
		extract(month from order_purchase_timestamp) as month_no
	from orders
) o
join order_items oi
on o.order_id = oi.order_id
group by 1
order by 2 desc

/*
2.The inventory team is interested in identifying products that have sales volumes above the overall average. 
Write a query that uses a subquery to filter products with a total quantity sold above the average quantity.
*/
select
	product_id,
	count(*) as total_order
from order_items
group by 1
having count(*)>(
	select 
		avg(quantity)
	from (
		select count(order_item_id) as quantity
		from order_items
		group by product_id
	)
)
order by 2 desc

/*
3.To understand seasonal sales patterns, the finance team is analysing the monthly revenue trends over the past year (year 2018). 
Run a query to calculate total revenue generated each month and identify periods of peak and low sales. 
Export the data to Excel and create a graph to visually represent revenue changes across the months. 
*/
select 
	extract (month from order_purchase_timestamp) month_no,
	to_char(order_purchase_timestamp, 'month') month_name,
	round(sum(oi.price)) total_revenue
from orders o
join order_items oi
on o.order_id = oi.order_id
where extract(year from order_purchase_timestamp) = 2018
group by month_name,month_no
order by month_no

/*
4.A loyalty program is being designed  for Amazon India. 
Create a segmentation based on purchase frequency: ‘Occasional’ for customers with 1-2 orders, ‘Regular’ for 3-5 orders, and ‘Loyal’ for more than 5 orders. 
Use a CTE to classify customers and their count and generate a chart in Excel to show the proportion of each segment.
*/

with cte as	
	(
	select 
		customer_id,
		case 
			when total_orders < 3 then 'Occasional'
			when total_orders < 6 then 'Regular'
			else 'Loyal'
		end as Customer_type
	from(
		select
			customer_id,
			count(order_id) total_orders
		from orders
		group by 1
	)	
)
select 
	customer_type,
	count(customer_id) count
from cte
group by 1

/*
5. Amazon wants to identify high-value customers to target for an exclusive rewards program. 
You are required to rank customers based on their average order value (avg_order_value) to find the top 20 customers.
*/
with cte as
(
	select *
		o.customer_id,
		round(avg(payment_value),1) Avg_order_value,
		rank() over (order by round(avg(payment_value),1) desc) as customer_rnk
	from orders o
	join payments p
	on o.order_id=p.order_id
	group by 1
)
select 
	customer_id,
	avg_order_value,
	customer_rnk
from cte
where customer_rnk <21


with order_total as(
	select
		order_id,
		sum(payment_value) total_payment
	from payments
	group by order_id
),
aov as(
	select
		o.customer_id,
		round(avg(total_payment)) avg_order_value,
		rank() over (order by round(avg(total_payment)) desc) cust_rnk
	from orders o
	join order_total ot
	on o.order_id=ot.order_id
	group by 1
)
select 
	customer_id,
	avg_order_value,
	cust_rnk
from aov
where cust_rnk < 21

/*
6.Amazon wants to analyze sales growth trends for its key products over their lifecycle. 
Calculate monthly cumulative sales for each product from the date of its first sale. 
Use a recursive CTE to compute the cumulative sales (total_sales) for each product month by month.
*/


with monthly_sales as(
	select
		product_id,
		date_trunc('month',o.order_purchase_timestamp) sales_month,
		sum(oi.price) total_sales_monthly
	from orders o
	join order_items oi
	on o.order_id = oi.order_id
	group by 1,2
	order by 1,2
)
select
	product_id,
	sales_month, 
	sum(total_sales_monthly) over (partition by product_id order by sales_month) total_sales
from monthly_sales
order by 1,2

set search_path to amazon_brazil

/*
7.To understand how different payment methods affect monthly sales growth, 
Amazon wants to compute the total sales for each payment method and calculate the month-over-month growth rate for the past year (year 2018). 
Write query to first calculate total monthly sales for each payment method, then compute the percentage change from the previous month.
*/
with cte as(
select 
	payment_type,
	date_trunc('month',order_purchase_timestamp) month_timestamp,
	sum(payment_value) monthly_revenue
from payments p
join orders o
on p.order_id = o.order_id
where extract(year from order_purchase_timestamp) = 2018
group by 1,2
),
cte2 as(
select 
	payment_type,
	to_char(month_timestamp, 'mm-yyyy') sales_month,
	monthly_revenue,
	lag(monthly_revenue) over (partition by payment_type order by month_timestamp) prev_month_sales
from cte 
)
select 
	*,
	round(((monthly_revenue - prev_month_sales) * 100.0/prev_month_sales),2) as month_change
from cte2
where prev_month_sales is not null and prev_month_sales <> 0
ORDER BY payment_type, sales_month;
