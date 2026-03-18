show search_path;

set search_path to assignment;


select * from customers;

select * from products;

select * from sales;

select  * from inventory;

-- PART 2

-- SUBQUERY QUESTIONS

-- 51. Which customers have spent more than the average spending of all customers?
select customer_id, sum(total_amount) as total_spent
from sales 
group by customer_id
having sum(total_amount) > (select avg(total_amount)
from (select sum(total_amount) as total_amount
from sales
group by customer_id));

-- 52. Which products are priced higher than the average price of all products?
select product_id, product_name, price
from products
where price > (select avg(price)
from products);

-- 53. Which customers have never made a purchase?
select customer_id, first_name, last_name
from customers
where customer_id not in (select customer_id
from sales);

-- 54. Which products have never been sold?
select product_id, product_name
from products
where product_id not in (select product_id from sales);

-- 55. Which customer made the single most expensive purchase?
select customer_id, first_name,last_name
from  customers 
where customer_id = (select customer_id from sales 
order by total_amount desc 
limit 1);

-- 56. Which products have total sales greater than the average total sales across all products?
select product_id, sum(total_amount) as total_sales
from sales
group by product_id
having sum(total_amount) > (select avg(total_sales)
from (select sum(total_amount) as total_sales
from sales
group by product_id));

-- 57. Which customers registered earlier than the average registration date?
select customer_id, first_name, last_name, registration_date
from customers
where registration_date < (select to_timestamp(avg(extract(epoch from registration_date)))
from customers);

-- 58. Which products have a price higher than the average price within their own category?
select product_name, category, price
from products as p1
where price > (select avg(price)
from products as p2 
where p1.category = p2.category);

-- 59. Which customers have spent more than the customer with ID = 10?
select customer_id, sum(total_amount) as total_spent
from sales
group by customer_id
having sum(total_amount) > (select sum(total_amount)
from sales
where customer_id = 10);

-- 60. Which products have total quantity sold greater than the overall average quantity sold?
select product_id, sum(quantity_sold) as ttl_qty_sold
from sales
group by product_id
having sum(quantity_sold) > (select avg(total_quantity)
from  (select sum(quantity_sold) as total_quantity
from sales
group by product_id));


-- COMMON TABLE EXPRESSIONS (CTEs)

-- 61. Create an intermediate result that calculates the total amount spent by each customer,
--     then determine which customers are the top 5 highest spenders.
with customer_totals as (select customer_id, sum(total_amount) as amount_spent
from sales s
group by customer_id
)
select customer_id, amount_spent
from customer_totals
order by amount_spent desc
limit 5;

-- 62. Create an intermediate result that calculates total quantity sold per product,
--     then determine which products are the top 3 most sold.
with product_totals as (select product_id, sum(quantity_sold) as total_quantity
from sales s
group by product_id
)
select product_id, total_quantity
from product_totals
order by total_quantity desc
limit 3;

-- 63. Create an intermediate result showing total sales per product category,
--     then determine which category generates the highest revenue.
WITH category_sales as (select p.category, sum(s.total_amount) as total_sales
from sales s
join products p
on s.product_id = p.product_id
group by p.category
)
select category, total_sales
from category_sales
order by total_sales desc
limit 1;

-- 64. Create an intermediate result that calculates the number of purchases per customer,
--     then identify customers who purchased more than twice.
with purchases as (select customer_id, count(*) as purchases
from customers c
group by customer_id
)
select customer_id,quantity_sold
from sales s
where quantity_sold > 2;

-- 65. Create an intermediate result that calculates the total quantity sold per product,
--     then determine which products sold more than the average quantity sold.
with total_products as (select product_id, sum(quantity_sold) as total_quantity
from sales s
group by product_id
)
select product_id, total_quantity
from total_products
where total_quantity > (select avg(total_quantity)
from total_products);

-- 66. Create an intermediate result that calculates total spending per customer,
--     then determine which customers spent more than the average spending.
with customer_totals as (select customer_id, sum(total_amount) as total_spending
from sales s
group by customer_id
)
select customer_id, total_spending
from customer_totals
where total_spending > (select avg(total_spending)
from customer_totals);

-- 67. Create an intermediate result that calculates total revenue per product,
--     then list the products ordered from highest revenue to lowest.
with products_revenue as (select product_id, sum(total_amount) as total_revenue
from sales s
group by product_id
)
select product_id, total_revenue
from products_revenue
order by total_revenue desc;

-- 68. Create an intermediate result showing monthly sales totals,
--     then determine which month had the highest revenue.
with monthly_sales as (select date_trunc('month', sale_date) as month,
sum(total_amount) as total_revenue
from sales s
group by date_trunc('month', sale_date)
)
select month, total_revenue
from monthly_sales
order by total_revenue desc
limit 1;

-- 69. Create an intermediate result that calculates the number of sales per product,
--     then determine which products were purchased by more than three customers.
with product_sales as (select product_id, count(customer_id) as sales_count
from sales s
group by product_id
)
select product_id, sales_count
from product_sales
where sales_count > 3;

-- 70. Create an intermediate result showing total quantity sold per product,
--     then identify products that sold less than the average quantity sold.
with product_totals as (select product_id, sum(quantity_sold) as total_quantity
from sales s
group by product_id
)
select product_id, total_quantity
from product_totals
where total_quantity < (select avg(total_quantity)
from product_totals);


-- WINDOW FUNCTION QUESTIONS

-- 71. Rank customers based on the total amount they have spent.
select customer_id,sum(total_amount) as total_spent,
dense_rank() over (order by sum(total_amount) desc)
from sales s
group by customer_id;

-- 72. Rank products based on total quantity sold.
select product_id,sum(quantity_sold) as total_sold,
dense_rank() over (order by sum(quantity_sold) desc)
from sales s
group by product_id;

-- 73. Identify the 3rd highest spending customer.
select customer_id, total_spent
from (select customer_id,sum(total_amount) as total_spent,
row_number() over (order by sum(total_amount) desc) as rank
from sales s
group by customer_id)
where rank = 3;

-- 74. Identify the 2nd most expensive product.
select product_id, most_expensive
from (select product_id,sum(price) as most_expensive,
row_number() over (order by sum(price) desc) as rank
from products p
group by product_id) 
where rank = 2;

-- 75. Show the ranking of products within each category based on price.
select category,product_id,price,
row_number() over (partition by category order by price desc) as price_rank
from products p;

-- 76. Show the ranking of customers based on the number of purchases they made.
select customer_id, quantity_sold,
rank() over (order by quantity_sold desc)
from (select customer_id, quantity_sold, count(*)
from sales s
group by customer_id,quantity_sold);

-- 77. Show the running total of sales amounts ordered by sale_date.
select sale_date,total_amount,
sum(total_amount) over(order by sale_date) as running_total
from sales s
order by sale_date;

-- 78. Show the previous sale amount for each sale ordered by sale_date.
select sale_date,total_amount,
lag(total_amount) over(order by sale_date) as previous_amount
from sales s
order by sale_date;

-- 79. Show the next sale amount for each sale ordered by sale_date.
select sale_date,total_amount,
lead(total_amount) over(order by sale_date) as next_amount
from sales s
order by sale_date;

-- 80. Divide customers into 4 groups based on total spending.
select customer_id, total_amount,
ntile(4) over(order by total_amount desc) as spending_categories
from (select customer_id,sum(total_amount)as total_amount
from sales s
group by customer_id);


-- ADVANCED ANALYTICAL QUESTIONS

-- 81. Which customers bought products in more than one category?
select customer_id
from sales s
join products p 
on s.product_id = p.product_id
group by customer_id
having count(distinct p.category) > 1;

-- 82. Which customers purchased products within 7 days of registering?
select distinct c.customer_id, c.first_name, c.last_name
from customers c
join sales s 
on c.customer_id = s.customer_id
where s.sale_date <= c.registration_date + interval '7 days';

-- 83. Which products have lower stock remaining than the average stock quantity?
select product_name, stock_quantity
from products
where stock_quantity < (select avg(stock_quantity) 
from products);

-- 84. Which customers purchased the same product more than once?
select customer_id, product_id, count(*) as purchase_count
from sales
group by customer_id, product_id
having count(*) > 1;

-- 85. Which product categories generated the highest total revenue?
select p.category,sum(s.total_amount) as total_revenue
from sales s
join products p 
on s.product_id = p.product_id
group by p.category
order by total_revenue desc;

-- 86. Which products are among the top 3 most sold products?
select p.product_id,p.product_name,
count(s.sale_id) as total_sales
from sales s
join products p 
on s.product_id = p.product_id
group by p.product_id, p.product_name
order by total_sales desc
limit 3;

-- 87. Which customers purchased the most expensive product?
select distinct c.customer_id, c.first_name, p.product_name, p.price
from customers c
join sales s 
on c.customer_id = s.customer_id
join products p 
on s.product_id = p.product_id
where p.price = (select max(price) 
from products);

-- 88. Which products were purchased by the highest number of unique customers?
with customer_count as (select s.product_id,p.product_name,
count(distinct s.customer_id) as unique_customers
from sales s
join products p 
on s.product_id = p.product_id
group by s.product_id, p.product_name
)
select product_id, product_name, unique_customers
from customer_count
where unique_customers = (select max(unique_customers)
from customer_count);

-- 89. Which customers made purchases above the average sale amount?
select distinct c.customer_id, c.first_name,c.last_name
from customers c
join sales s 
on c.customer_id = s.customer_id
where s.total_amount > (select avg(total_amount) 
from sales);

-- 90. Which customers purchased more products than the average quantity purchased per customer?
select customer_id, first_name, total_products
from (select c.customer_id,c.first_name,count(s.product_id) as total_products,
avg(count(s.product_id)) over () as avg_products
from customers c
join sales s 
on c.customer_id = s.customer_id
group by c.customer_id, c.first_name)
where total_products > avg_products;

-- ADVANCED WINDOW + ANALYTICAL PROBLEMS


-- 91. Which customers rank in the top 10% of spending?
select customer_id, total_spent
from (select customer_id,sum(total_amount) as total_spent,
ntile(10) over (order by sum(total_amount) desc) as spending_rank
from sales
group by customer_id)
where spending_rank = 1;

-- 92. Which products contribute to the top 50% of total revenue?
select product_id, revenue
from (select product_id,sum(quantity_sold * total_amount) as revenue,
cume_dist() over (order by sum(quantity_sold * total_amount) desc) as revenue_rank
from sales
group by product_id)
where revenue_rank <= 0.5;

-- 93. Which customers made purchases in consecutive months?
select customer_id
from (select customer_id,date_trunc('month', sale_date) as sale_month,
lag(date_trunc('month', sale_date)) 
over (partition by customer_id order by date_trunc('month', sale_date)) as prev_month
from sales)
where sale_month = prev_month + interval '1 month';

-- 94. Which products experienced the largest difference between stock quantity and total quantity sold?
select p.product_id,p.product_name,i.stock_quantity,
sum(s.quantity_sold) as total_sold,
abs(i.stock_quantity - sum(s.quantity_sold)) as quantity_diff
from products p
join sales s on p.product_id = s.product_id
join inventory i on p.product_id = i.product_id
group by p.product_id, p.product_name, i.stock_quantity
order by quantity_diff desc;

-- 95. Which customers have spending above the average spending of their membership tier?
select customer_id, membership_status, total_spent
from (select c.customer_id,c.membership_status,
sum(s.quantity_sold * s.total_amount) as total_spent,
avg(sum(s.quantity_sold * s.total_amount)) over (partition by c.membership_status) as avg_spending
from customers c
join sales s 
on c.customer_id = s.customer_id
group by c.customer_id, c.membership_status)
where total_spent > avg_spending;

-- 96. Which products have higher sales than the average sales within their category?
select product_id, category, total_sales
from (select p.product_id,p.category,sum(s.quantity_sold * p.price) as total_sales,
avg(sum(s.quantity_sold * p.price)) over(partition by p.category) as avg_sales
from products p
join sales s 
on p.product_id = s.product_id
group by p.product_id, p.category)
where total_sales > avg_sales;

-- 97. Which customer made the largest single purchase relative to their total spending?
select customer_id, max(quantity_sold * total_amount) / sum(quantity_sold * total_amount) as purchase_ratio
from sales
group by customer_id
order by purchase_ratio desc
limit 1;

-- 98. Which products rank among the top 3 most sold products within each category?
select product_id,product_name,category, total_sold
from (select p.product_id,p.product_name,p.category,sum(s.quantity_sold) as total_sold,
row_number() over (partition by p.category order by sum(s.quantity_sold) desc) as rank
from products p
join sales s
on p.product_id = s.product_id
group by p.product_id, p.category)
where rank <= 3;

-- 99. Which customers are tied for the highest total spending?
with customer_totals as (select customer_id, sum(quantity_sold * total_amount) as total_spent
from sales
group by customer_id
)
select customer_id, total_spent
from customer_totals
where total_spent = (
select max(total_spent) from customer_totals);

-- 100. Which products generated sales every year present in the dataset?
select product_id
from sales
group by product_id
having count(distinct extract(year from sale_date)) = (select count(distinct extract(year from sale_date)) from sales);