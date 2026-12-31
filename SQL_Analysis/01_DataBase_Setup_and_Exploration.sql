CREATE DATABASE IF NOT EXISTS Food_Delivery_Analytics;
USE Food_Delivery_Analytics;
SELECT DATABASE();
SHOW TABLES;
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM restaurants;
SELECT COUNT(*) FROM riders;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;
SELECT COUNT(*) FROM deliveries;
SELECT COUNT(*) FROM payments;
-- What is inside each table 
DESCRIBE customers;
DESCRIBE restaurants;
DESCRIBE riders;
DESCRIBE orders;
DESCRIBE order_items;
DESCRIBE deliveries;
DESCRIBE payments;
-- Orders 
SELECT *
FROM orders
LIMIT 10;
--  Order Items 
SELECT *
FROM order_items
LIMIT 10;
-- Deliveries 
SELECT *
FROM deliveries
LIMIT 10;
-- Payments 
SELECT *
FROM payments
LIMIT 10;
-- Date Columns 
SELECT signup_date
FROM customers
LIMIT 10;
SELECT joining_date
FROM riders
LIMIT 10; 
-- Primary key completeness and uniqueness checks 
SELECT
    'customers' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(customer_id) AS non_null_ids,
    COUNT(DISTINCT customer_id) AS unique_ids
FROM customers
UNION ALL
SELECT
    'restaurants',
    COUNT(*),
    COUNT(restaurant_id),
    COUNT(DISTINCT restaurant_id)
FROM restaurants
UNION ALL
SELECT
    'riders',
    COUNT(*),
    COUNT(rider_id),
    COUNT(DISTINCT rider_id)
FROM riders
UNION ALL
SELECT
    'orders',
    COUNT(*),
    COUNT(order_id),
    COUNT(DISTINCT order_id)
FROM orders
UNION ALL
SELECT
    'order_items',
    COUNT(*),
    COUNT(order_item_id),
    COUNT(DISTINCT order_item_id)
FROM order_items
UNION ALL
SELECT
    'deliveries',
    COUNT(*),
    COUNT(delivery_id),
    COUNT(DISTINCT delivery_id)
FROM deliveries
UNION ALL
SELECT
    'payments',
    COUNT(*),
    COUNT(payment_id),
    COUNT(DISTINCT payment_id)
FROM payments;   
-- Checking NULL values in important relationship tables 
SELECT
    COUNT(*) AS total_orders,
    SUM(customer_id IS NULL) AS null_customer_ids,
    SUM(restaurant_id IS NULL) AS null_restaurant_ids,
    SUM(rider_id IS NULL) AS null_rider_ids
FROM orders; 
