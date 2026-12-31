-- Q1: Overall Business KPIs (Total Order Value, Orders, Unique Customers and AOV)
SELECT SUM(total_amount)AS total_order_value,COUNT(*) AS total_orders,COUNT(DISTINCT(customer_id)) AS unique_customers,
ROUND(((SUM(total_amount)/COUNT(*))),2) AS AOV 
FROM orders;
-- Q2: Monthly Order Value and Average Order Value Analysis
SELECT MONTHNAME(order_date) AS month_name, SUM(total_amount)  AS total_order_value,COUNT(*) AS total_orders,ROUND(((SUM(total_amount)/COUNT(*))),2) AS average_order_value 
FROM orders
GROUP BY month_name,MONTH(order_date)
ORDER BY MONTH(order_date);
-- Q3: Order Status Distribution and Order Value Contribution
SELECT order_status,COUNT(*) AS total_orders,
ROUND(((COUNT(*)*100)/(SELECT COUNT(*) FROM orders)),2) AS order_percentage,SUM(total_amount) AS total_order_value
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC; 
-- Q4: Top 10 Customers Ranked by Total Order Value
SELECT customer_id,COUNT(*) AS total_orders,SUM(total_amount) AS total_order_value,ROUND(((SUM(total_amount)/COUNT(*))),2) AS average_order_value
FROM orders
GROUP BY customer_id
ORDER BY total_order_value DESC
LIMIT 10;
-- Q5: Customer Segment-wise Order Volume and Order Value Analysis
SELECT c.customer_segment,COUNT(DISTINCT(c.customer_id)) AS total_customers ,COUNT(o.order_id) AS total_orders,
SUM(o.total_amount) AS total_order_value,ROUND(((SUM(o.total_amount)/COUNT(o.order_id))),2) AS average_order_value
FROM customers c
JOIN orders o ON 
	c.customer_id=o.customer_id
GROUP BY c.customer_segment
ORDER BY total_order_value DESC;
-- Q6: Top 10 Restaurants Ranked by Total Order Value
SELECT r.restaurant_name AS restaurant_name,r.restaurant_id AS restaurant_id, COUNT(o.order_id) AS total_orders,
SUM(o.total_amount) AS total_order_value,ROUND(SUM(o.total_amount)/COUNT(o.order_id),2) AS average_order_value
FROM restaurants r
JOIN orders o ON 
	r.restaurant_id=o.restaurant_id
GROUP BY r.restaurant_name,r.restaurant_id
ORDER BY total_order_value DESC
LIMIT  10;
-- Q7: Cuisine-wise Restaurant, Order Volume and Order Value Analysis
SELECT r.cuisine_type,COUNT(DISTINCT(r.restaurant_id)) AS total_restaurants,COUNT(o.order_id) AS total_orders,
SUM(o.total_amount) AS total_order_value,ROUND(SUM(o.total_amount)/COUNT(o.order_id),2) AS average_order_value
FROM restaurants r
JOIN orders o ON 
	r.restaurant_id=o.restaurant_id
GROUP BY r.cuisine_type
ORDER BY total_order_value DESC;
-- Q8: Delivery Performance Metrics by SLA Status
SELECT COUNT(*) AS total_deliveries,ROUND(AVG(actual_delivery_mins),2) AS avg_actual_delivery_time,
ROUND(AVG(estimated_delivery_mins),2) AS avg_estimated_delivery_time,ROUND(AVG(distance_km),2) AS avg_distance_km, 
ROUND(((SUM(sla_status = 'Severe Breach (>15m)')*100 )/(COUNT(*))),2) AS overall_sla_breach_percentage
FROM deliveries;
-- Q9: Top 10 Highest-Rated Riders with at Least 10 Deliveries
SELECT r.rider_name AS rider_name,r.rider_id AS rider_id,
COUNT(d.delivery_id) AS total_deliveries,ROUND(AVG(d.actual_delivery_mins),2) AS avg_actual_delivery_time,
ROUND(AVG(d.estimated_delivery_mins),2) AS avg_estimated_delivery_time,ROUND(AVG(d.delivery_rating),2) AS avg_delivery_rating,
ROUND(AVG(d.distance_km),2) AS avg_distance_km
FROM riders r
JOIN deliveries d ON 
	r.rider_id=d.rider_id
GROUP BY rider_name,rider_id
HAVING COUNT(d.delivery_id)>=10
ORDER BY avg_delivery_rating DESC
LIMIT 10;
-- Q10: Payment Method-wise Transaction and Successful Payment Analysis
SELECT payment_method,COUNT(*) AS total_transactions,SUM(amount_paid) AS total_amount_paid,
ROUND(AVG(amount_paid),2) AS avg_amount_paid,SUM(payment_status='Successful') AS total_successful_payments,
SUM(payment_status='Refunded') AS total_refunded_payments,SUM(payment_status='Failed') AS total_failed_payments,
ROUND((((SUM(payment_status='Successful'))*100)/(COUNT(*))),2) AS successful_payment_percentage
FROM payments 
GROUP BY payment_method
ORDER BY total_amount_paid DESC;
-- Q11: Cancellation Reason-wise Order Count and Order Value Analysis 
SELECT
    cancellation_reason,
    COUNT(*) AS total_cancelled_orders,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM orders
         WHERE order_status = 'Cancelled'
         AND cancellation_reason <> 'N/A'),
        2
    ) AS cancelled_orders_percentage,
    SUM(total_amount) AS total_cancelled_order_value
FROM orders
WHERE order_status = 'Cancelled'
  AND cancellation_reason <> 'N/A'
GROUP BY cancellation_reason
ORDER BY total_cancelled_orders DESC; 
-- Q12: Delivery Delay and SLA Breach Analysis by Traffic Level
SELECT traffic_level,COUNT(*) AS total_deliveries,ROUND(AVG(actual_delivery_mins),2) AS avg_delivery_time,
ROUND(AVG(estimated_delivery_mins),2) AS avg_estimated_delivery_time,ROUND(AVG(actual_delivery_mins-estimated_delivery_mins),2) AS actual_delivery_delay,
ROUND((SUM(sla_status = 'Severe Breach (>15m)') * 100.0 / COUNT(*)),2) AS severe_breach_percentage
FROM deliveries
GROUP BY traffic_level
ORDER BY actual_delivery_delay DESC;
-- Q13: Repeat Customer and One-Time Customer Analysis
SELECT (SUM(no_of_orders >1)) AS repeated_customers,
(SUM(no_of_orders=1)) AS one_time_customers,(COUNT(DISTINCT(customer_id))) AS unique_customers,
ROUND(((SUM((no_of_orders>1)))*100.0)/(COUNT(DISTINCT(customer_id))),2) AS repeated_customer_percentage
FROM (
SELECT customer_id,COUNT(*) AS no_of_orders
FROM orders 
GROUP BY customer_id) AS proportion_check;
-- Q14: Customer Order Frequency Segmentation and Distribution
SELECT
    customer_category,
    COUNT(customer_id) AS total_customers,
    ROUND(
        COUNT(customer_id) * 100.0 /
        (SELECT COUNT(DISTINCT customer_id) FROM orders),
        2
    ) AS customer_percentage
FROM (
    SELECT
        customer_id,
        total_orders,
        CASE
            WHEN total_orders = 1 THEN 'One-Time Customer'
            WHEN total_orders BETWEEN 2 AND 5 THEN 'Occasional Customer'
            WHEN total_orders BETWEEN 6 AND 10 THEN 'Frequent Customer'
            WHEN total_orders > 10 THEN 'Heavy Customer'
        END AS customer_category
    FROM (
        SELECT
            customer_id,
            COUNT(*) AS total_orders
        FROM orders
        GROUP BY customer_id
    ) AS customer_counts
) AS customer_categories
GROUP BY customer_category
ORDER BY total_customers DESC;
-- Q15: Customer Segment-wise Average Order Value per Customer Analysis
SELECT c.customer_segment,COUNT(DISTINCT c.customer_id) AS total_customers,COUNT(o.order_id) AS total_orders,
SUM(o.total_amount) AS total_order_value,(SUM(o.total_amount)/COUNT(o.order_id)) AS average_order_value,(SUM(o.total_amount)/COUNT(c.customer_id)) AS aov_per_customer
FROM customers c
LEFT JOIN orders o ON 
	c.customer_id=o.customer_id
GROUP BY c.customer_segment
ORDER BY aov_per_customer DESC;
-- Q16: Monthly Order Volume and Contribution Analysis
SELECT MONTH(order_date) AS month_number,MONTHNAME(order_date) AS month_name,COUNT(*) AS total_orders,
ROUND(COUNT(*)*100.0/(SELECT COUNT(*) FROM orders),2) AS monthly_contribution_percentage
FROM orders
GROUP BY month_number,month_name
ORDER BY month_number;
-- Q17: Monthly Average Order Value and Total Order Value Analysis
SELECT MONTH(order_date) AS month_number,MONTHNAME(order_date) AS month_name,COUNT(*) AS total_orders,
SUM(total_amount) AS total_order_value,ROUND(SUM(total_amount)/ COUNT(*),2) AS average_order_value
FROM orders
GROUP BY month_number,month_name
ORDER BY month_number;
-- Q18: Top 10 Restaurants by Average Order Value (Minimum 20 Orders)
SELECT r.restaurant_name AS restaurant_name,r.restaurant_id AS restaurant_id,COUNT(o.order_id) AS total_orders,
SUM(o.total_amount) AS total_order_value,(SUM(o.total_amount)/COUNT(o.order_id)) AS average_order_value
FROM restaurants r
JOIN orders o ON 
	r.restaurant_id=o.restaurant_id
GROUP BY r.restaurant_name,r.restaurant_id
HAVING COUNT(o.order_id) >=20
ORDER BY average_order_value DESC
LIMIT 10;
-- Q19: High-Volume Restaurants with Below-Average Order Value
SELECT r.restaurant_name AS restaurant_name,COUNT(o.order_id) AS total_orders,
ROUND(SUM(o.total_amount),2) AS total_order_value,ROUND(SUM(o.total_amount)/COUNT(o.order_id),2) AS restaurant_average_order_value,
(SELECT (SUM(total_amount)/COUNT(order_id)) 
FROM orders ) AS overall_platform_aov
FROM restaurants r
JOIN orders o ON 
	r.restaurant_id=o.restaurant_id
GROUP BY r.restaurant_name,r.restaurant_id
HAVING COUNT(o.order_id)>=50 
AND restaurant_average_order_value<overall_platform_aov
ORDER BY total_orders DESC;
-- Q20: Cuisine-wise Restaurant Rating Analysis
SELECT cuisine_type,COUNT(restaurant_id) AS total_restaurant,ROUND(AVG(rating),2) AS avg_rest_rating,
ROUND(MAX(rating),2) AS max_rating,ROUND(MIN(rating),2) AS min_rating
FROM restaurants
GROUP BY cuisine_type 
ORDER BY avg_rest_rating DESC;
-- Q21: Food Category-wise Sales Volume and Sales Value Analysis
SELECT category,SUM(quantity) AS total_quantity_sold,COUNT(order_item_id) AS total_order_items,
SUM(total_price) AS total_sales_value,ROUND(SUM(total_price)/COUNT(order_item_id),2) AS avg_sales_value_per_order_item
FROM order_items
GROUP BY category
ORDER BY total_sales_value DESC;
-- Q22: Top 10 Food Items Ranked by Total Sales Value
SELECT item_name,category,SUM(quantity) AS total_quantity_sold,COUNT(*) AS total_order_items,
SUM(total_price) AS total_sales_value
FROM order_items
GROUP BY item_name,category
ORDER BY total_sales_value DESC
LIMIT 10;
-- Q23: Top 10 Food Items Ranked by Total Quantity Sold
SELECT item_name,category,SUM(quantity) AS total_quantity_sold,SUM(total_price) AS total_sales_value
FROM order_items 
GROUP BY item_name,category
ORDER BY total_quantity_sold DESC
LIMIT 10; 
-- Q24: Delivery Delay and Severe SLA Breach Analysis by Traffic Level
SELECT traffic_level,COUNT(*) AS total_deliveries,ROUND(AVG(actual_delivery_mins),2) AS avg_actual_delivery_time,
ROUND(AVG(estimated_delivery_mins),2) AS avg_estimated_delivery_time,
ROUND(AVG( (actual_delivery_mins)-(estimated_delivery_mins)),2) AS avg_delivery_delay,
SUM(sla_status = 'Severe Breach (>15m)') * 100.0 / COUNT(*) AS severe_breach_percentage
FROM deliveries
GROUP BY traffic_level
ORDER BY avg_delivery_delay DESC;
-- Q25: Delivery Time and SLA Breach Analysis by Weather Condition
SELECT weather_condition,COUNT(*) AS total_deliveries,ROUND(AVG(actual_delivery_mins),2) AS avg_actual_delivery_time,
ROUND(AVG(estimated_delivery_mins),2) AS avg_estimated_delivery_time,
ROUND(AVG( (actual_delivery_mins)-(estimated_delivery_mins)),2) AS avg_delivery_delay, 
ROUND(SUM(sla_status = 'Severe Breach (>15m)') * 100.0 / COUNT(*),2) AS percentage_of_severe_breach
FROM deliveries
GROUP BY weather_condition
ORDER BY avg_actual_delivery_time DESC;
-- Q26: Top 10 Riders Ranked by Delivery Rating (Minimum 10 Deliveries)
SELECT r.rider_id AS rider_id,r.rider_name AS rider_name,
COUNT(d.delivery_id) AS total_deliveries,ROUND(AVG(d.actual_delivery_mins),2) AS avg_actual_delivery_time,
ROUND(AVG(d.delivery_rating),2) AS avg_delivery_rating,
ROUND(AVG(d.distance_km),2) AS avg_distance
FROM riders r 
JOIN deliveries d ON 
	r.rider_id=d.rider_id
GROUP BY rider_id,rider_name
HAVING COUNT(d.delivery_id)>=10
ORDER BY avg_delivery_rating DESC
LIMIT 10;
-- Q27: Payment Method-wise Transaction Volume and Successful Payment Analysis
SELECT payment_method,COUNT(*) AS total_transactions,
SUM(amount_paid) AS total_transaction_value,ROUND(AVG(amount_paid),2) AS avg_transaction_amt,
SUM(payment_status='Successful') AS successful_transactions,
ROUND(SUM(payment_status = 'Successful') * 100.0 / COUNT(*), 2) AS successful_payment_percentage
FROM payments
GROUP BY payment_method
ORDER BY total_transaction_value DESC;
-- Q28: Top 10 Customers Ranked by Total Order Value
SELECT c.customer_id AS customer_id,c.customer_name AS customer_name,c.customer_segment AS customer_segment,
COUNT(o.order_id) AS total_orders,SUM(o.total_amount) AS total_order_value,
(SUM(o.total_amount)/COUNT(o.order_id)) AS average_order_value
FROM customers c
JOIN orders o ON 
	c.customer_id=o.customer_id
GROUP BY c.customer_name,c.customer_id,c.customer_segment
ORDER BY total_order_value DESC
LIMIT 10;