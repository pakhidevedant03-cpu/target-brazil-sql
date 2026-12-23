# Import the dataset and do usual exploratory analysis steps like checking the structure & characteristics of the dataset: 
#1. Data type of all columns in the "customers" table. 
#2. Get the time range between which the orders were placed. 
#3. Count the Cities & States of customers who ordered during the given period. 



SELECT * 
FROM `kinetic-calling-518511-v3`.TARGET_SQL.customers
LIMIT 10;

SELECT * 
FROM `kinetic-calling-518511-v3`.TARGET_SQL.geolocation
LIMIT 5;


#2. Get the time range between which the orders were placed. 
SELECT
MIN(order_purchase_timestamp) AS start_time,
MAX(order_purchase_timestamp) AS end_time
FROM `kinetic-calling-518511-v3`.TARGET_SQL.orders;

#3. Display the Cities & States of customers who ordered during the given period.
SELECT
c.customer_city, c.customer_State
FROM `kinetic-calling-518511-v3`.TARGET_SQL.orders as o
JOIN `kinetic-calling-518511-v3`.TARGET_SQL.customers as c
ON o.customer_id = c.customer_id
WHERE EXTRACT(YEAR FROM o.order_purchase_timestamp) = 2018
AND EXTRACT(MONTH FROM order_purchase_timestamp) BETWEEN 1 AND 3;

#Is there a growing trend in the no. of orders placed over the past years?
SELECT 
EXTRACT(MONTH FROM order_purchase_timestamp) as month,
COUNT(order_id) AS order_num
FROM `kinetic-calling-518511-v3`.TARGET_SQL.orders
GROUP BY EXTRACT(MONTH FROM order_purchase_timestamp)
ORDER BY order_num DESC;

#During what time of the day, do the Brazilian customers mostly place their orders? (Dawn, Morning, Afternoon or Night) 
 #0-6 hrs : Dawn 
 #7-12 hrs : Mornings 
 #13-18 hrs : Afternoon 
 #19-23 hrs : Night 

SELECT 
EXTRACT(HOUR FROM order_purchase_timestamp) as time,
COUNT(order_id) AS order_num
FROM `kinetic-calling-518511-v3`.TARGET_SQL.orders
GROUP BY EXTRACT(HOUR FROM order_purchase_timestamp)
ORDER BY order_num DESC;

#Get the month on month no. of orders placed in each state. 
SELECT 
EXTRACT(MONTH FROM order_purchase_timestamp) AS month,
EXTRACT(YEAR FROM order_purchase_timestamp) AS year, 
COUNT(*) AS num_orders 
FROM `kinetic-calling-518511-v3`.TARGET_SQL.orders
GROUP BY year, month
ORDER BY year, month;

#How are the customers distributed across all the states? 
SELECT customer_city, customer_state, 
COUNT(DISTINCT customer_id) as customer_count
FROM `kinetic-calling-518511-v3`.TARGET_SQL.customers
GROUP BY customer_city, customer_state
ORDER BY customer_count DESC;

#Get the % increase in the cost of orders from year 2017 to 2018 (include months between Jan to Aug only).
#APPROACH: calculate total payments per year-->use lead window function to compare each years payments with previous year-->calculate % increase
WITH yearly_totals AS(
SELECT 
EXTRACT(YEAR FROM o.order_purchase_timestamp) AS year,
SUM(p.payment_value) AS total_payments
FROM `kinetic-calling-518511-v3`.TARGET_SQL.payments AS p
JOIN `kinetic-calling-518511-v3`.TARGET_SQL.orders as o
ON p.order_id = o.order_id
WHERE EXTRACT(YEAR FROM o.order_purchase_timestamp) IN (2017, 2018)
AND EXTRACT(MONTH FROM o.order_purchase_timestamp) BETWEEN 1 AND 8
GROUP BY EXTRACT(YEAR FROM o.order_purchase_timestamp)
),

yearly_comparisons AS(
SELECT
year,
total_payments,
LEAD(total_payments) OVER (ORDER BY year DESC) AS prev_year_payments
FROM yearly_totals
)

SELECT ROUND(((total_payments - prev_year_payments) / prev_year_payments)*100,2)
FROM yearly_comparisons; 


#Calculate the Total & Average value of order price and frieght(cost of transportation or shipping charges) for each state. 
SELECT 
c.customer_state,
AVG(price) AS avg_price,
SUM(price) AS sum_price,
AVG(freight_value) AS avg_freight,
SUM(freight_value) AS sum_freight
FROM `kinetic-calling-518511-v3`.TARGET_SQL.orders AS o
JOIN `kinetic-calling-518511-v3`.TARGET_SQL.order_items AS oi
ON o.order_id = oi.order_id
JOIN `kinetic-calling-518511-v3`.TARGET_SQL.customers as c
ON o.customer_id = c.customer_id
GROUP BY c.customer_state;

#Calculate number of days between purchasing, delivering, and estimated delivery.
SELECT order_id,
DATE_DIFF( DATE(order_delivered_customer_date), DATE(order_purchase_timestamp), DAY) AS days_to_delivery,
DATE_DIFF( DATE(order_delivered_customer_date), DATE(order_estimated_delivery_date), DAY) AS diff_estimated_delivery
FROM `kinetic-calling-518511-v3`.TARGET_SQL.orders;


#Find out the top 5 states with the highest & lowest average freight value.
SELECT c.customer_state,
AVG(freight_value) AS avg_freight_value
FROM `kinetic-calling-518511-v3`.TARGET_SQL.orders AS o
JOIN `kinetic-calling-518511-v3`.TARGET_SQL.order_items AS oi
ON o.order_id = oi.order_id
JOIN `kinetic-calling-518511-v3`.TARGET_SQL.customers AS c
ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY avg_freight_value DESC
LIMIT 5;

#Find out the top 5 states with the highest & lowest average delivery time. 

SELECT c.customer_state,
AVG(EXTRACT(DATE FROM o.order_delivered_customer_date) - EXTRACT(DATE FROM o.order_purchase_timestamp)) AS avg_time_to_delivery
FROM `kinetic-calling-518511-v3`.TARGET_SQL.orders AS o
JOIN `kinetic-calling-518511-v3`.TARGET_SQL.order_items AS oi
ON o.order_id = oi.order_id
JOIN `kinetic-calling-518511-v3`.TARGET_SQL.customers AS c
ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY avg_time_to_delivery DESC
LIMIT 5;

#Find the month on month no. of orders placed using different payment types.
SELECT payment_type,
EXTRACT(YEAR FROM order_purchase_timestamp) AS year,
EXTRACT(MONTH FROM order_purchase_timestamp) AS month,
COUNT(DISTINCT o.order_id) AS order_count
FROM `kinetic-calling-518511-v3`.TARGET_SQL.orders AS o 
INNER JOIN `kinetic-calling-518511-v3`.TARGET_SQL.payments AS p
ON o.order_id = p.order_id
GROUP BY p.payment_type, year, month
ORDER BY p.payment_type, year, month;

#Find the no. of orders placed on the basis of the payment installments that have been paid. 
SELECT payment_installments, 
COUNT(DISTINCT order_id) AS num_orders
FROM `kinetic-calling-518511-v3`.TARGET_SQL.payments
GROUP BY payment_installments;