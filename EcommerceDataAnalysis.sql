create database ecommerce_analysis;
use ecommerce_analysis;
select * from PAYMENTS;

#CREATING CUSTOMERS TABLE
create table customers(
	customer_id VARCHAR(50),
	customer_city VARCHAR(50),
	customer_state VARCHAR(50)
);

#CREATING TABLE ORDERS
create table orders (
	order_id VARCHAR(50),
	customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp DATETIME
);
    
#CREATING TABLE PRODUCTS
create table products(
	product_id VARCHAR(50),
    product_category VARCHAR(50)
);

#CREATE TABLE PAYMENTS
create table payments(
	order_id VARCHAR(50),
    payment_type VARCHAR(50),
    payment_value float
);

###############################################
#DATA ANALYSIS
###############################################
#ABOUT COMPANY SALES/ MONTHY REVENUE TRENDS

#FOR KNOWING COMPANY'S TOTAL SALES
select payment_type, SUM(payment_value)  AS total_sales
from payments
group by payment_type
order by total_sales desc;

#MONTHLY REVENUE TREND
select year(order_purchase_timestamp) as year,
month(order_purchase_timestamp) as month,
round(sum(p.payment_value),2) as monthly_revenue
from orders o 
join payments p on o.order_id = p.order_id
group by year,month
order by year,month desc; 

#MONTHS WITH HIGHEST REVENUE EACH YEAR
select year,month,revenue
from(
		select year(o.order_purchase_timestamp) as year,
		monthname(o.order_purchase_timestamp) as month,
		round(sum(p.payment_value),2)  as revenue,
		rank() over(
					partition by year(o.order_purchase_timestamp)
					order by round(sum(p.payment_value),2) desc
				) as rnk
		from orders o 
        join payments p on o.order_id = p.order_id
        group by year,month
	  ) ranked_data
where rnk=1;
######################################################
#STATE AND THEIR SALES

#FOR IDENTIFYING TOP STATES 
select customer_state,count(customer_id) AS top_10_states
from customers
group by customer_state
order by top_10_states desc
limit 10;

#AVERAGE ORDER BY STATE
select c.customer_state, round(avg(p.payment_value),2) as AverageOrderValue
from customers c 
join orders o on c.customer_id = o.customer_id
join payments p on o.order_id = p.order_id
group by c.customer_state
order by AverageOrderValue desc
limit 10;

#REVENUE CONTRIBUTION PERCENTAGE
select c.customer_state, sum(p.payment_value) as revenue,
concat(round( 
		sum(p.payment_value)/
        (select sum(payment_value) from payments) * 100,2),'%'
	) as revenue_percentage
from customers c
join orders o on c.customer_id = o.customer_id
join payments p on o.order_id = p.order_id
group by c.customer_state
order by revenue desc;

########################################################
#ABOUT CUSTOMERS

#CUSTOMER RETENTION ANALYSIS
select customer_id, count(order_id) as RepeatedOrders
from orders 
group by customer_id
having count(order_id)>1
order by RepeatedOrders desc
limit 10;

#TOTAL CUSTOMERS THAT ORDERED MORE THAN ONCE
select 
sum(CASE WHEN order_count = 1 THEN 1 ELSE 0 END) as NonRepeatingCustomers,
sum(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) as RepeatingCustomers
from(
	select count(order_id) as order_count
    from orders
    group by customer_id
)customer_orders;

#RANKING CUSTOMERS BY SPENDING
select 
	customer_id, 
	round(sum(payment_value),2) as Spendings,
	rank() over (order by sum(payment_value) desc) as Rankings
from orders o
join payments p on o.order_id = p.order_id
group by customer_id
limit 10; 


