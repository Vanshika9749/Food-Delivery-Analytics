USE Food_Delivery_Analytics;
-- 21 Delivery timestamp anomalies
SELECT
    delivery_id,
    order_id,
    rider_id,
    pickup_timestamp,
    delivery_timestamp,
    actual_delivery_mins,
    TIMESTAMPDIFF(
        MINUTE,
        pickup_timestamp,
        delivery_timestamp
    ) AS timestamp_duration_mins
FROM deliveries
WHERE delivery_timestamp < pickup_timestamp
ORDER BY delivery_id;
-- check whether there exist any other negative records other than these 21 records 
SELECT
    COUNT(*) AS total_records,
    SUM(actual_delivery_mins < 0) AS negative_actual_duration,
    SUM(actual_delivery_mins = 0) AS zero_actual_duration,
    MIN(actual_delivery_mins) AS minimum_duration,
    MAX(actual_delivery_mins) AS maximum_duration,
    AVG(actual_delivery_mins) AS average_duration
FROM deliveries; 
-- timestamp duration vs actual duration
SELECT
    COUNT(*) AS total_records,
    MIN(TIMESTAMPDIFF(
        MINUTE, pickup_timestamp, delivery_timestamp
    )) AS min_timestamp_duration,
    MAX(TIMESTAMPDIFF(
        MINUTE, pickup_timestamp, delivery_timestamp
    )) AS max_timestamp_duration,
    AVG(TIMESTAMPDIFF(
        MINUTE, pickup_timestamp, delivery_timestamp
    )) AS avg_timestamp_duration
FROM deliveries
WHERE delivery_timestamp >= pickup_timestamp;
 -- checking whether the difference is consistent or not 
SELECT
    MIN(actual_delivery_mins -
        TIMESTAMPDIFF(
            MINUTE,
            pickup_timestamp,
            delivery_timestamp
        )) AS min_difference,

    MAX(actual_delivery_mins -
        TIMESTAMPDIFF(
            MINUTE,
            pickup_timestamp,
            delivery_timestamp
        )) AS max_difference,

    AVG(actual_delivery_mins -
        TIMESTAMPDIFF(
            MINUTE,
            pickup_timestamp,
            delivery_timestamp
        )) AS avg_difference

FROM deliveries
WHERE delivery_timestamp >= pickup_timestamp;
/*
DELIVERY TIMESTAMP INVESTIGATION

1. Identified 21 records where delivery_timestamp
   precedes pickup_timestamp by 1-4 minutes.

2. Actual delivery duration for these records is
   positive (18-21 minutes).

3. For the remaining 3,857 records:
   - Timestamp-derived duration ranges from 0 to 74 minutes.
   - Average timestamp-derived duration = 29.3280 minutes.
   - Actual delivery duration exceeds timestamp-derived
     duration by 12-22 minutes.
   - Average difference = 17.0599 minutes.

DECISION:
No modifications were applied because the source of
these discrepancies could not be established.
Original values have been retained.
*/

-- Text Standardisation 
-- a) 
SELECT city,COUNT(*) AS no_of_occurences FROM customers
GROUP BY city
ORDER BY no_of_occurences DESC;  
-- b) inspect whitespace for custumers table 
SELECT city,COUNT(*) AS occurences FROM customers 
WHERE city<> TRIM(city)
GROUP BY city; 
-- c) Capitalisation consistency for customers table 
SELECT
    LOWER(city) AS standardised_city,
    COUNT(DISTINCT city) AS distinct_variations
FROM customers
GROUP BY LOWER(city)
HAVING COUNT(DISTINCT city) > 1;
-- d) inspect whitespace for restaurants table 
SELECT city,COUNT(*) AS occurrences FROM restaurants
WHERE city<> TRIM(CITY) 
GROUP BY city; 
-- e) Capitalisation consistency for restaurants table 
SELECT 
	LOWER(city) AS standardised_city,
	COUNT(DISTINCT city) AS distinct_variations
FROM restaurants
GROUP BY LOWER(city)
HAVING COUNT(DISTINCT city)>1; 
-- f) inspecting customer segment in customers table 
SELECT customer_segment,COUNt(*) AS cust_count 
FROM customers
GROUP BY customer_segment
ORDER BY cust_count DESC;
-- g) checking whitespaces and capitalisation inconsistency in customer_segment in customers table 
SELECT customer_segment FROM customers
WHERE customer_segment <> TRIM(customer_segment)
GROUP BY customer_segment;
SELECT LOWER(customer_segment) AS standardised_cust_segment,COUNT(DISTINCT customer_segment) AS distinct_variations
FROM customers 
GROUP BY LOWER(customer_segment)
HAVING COUNT(DISTINCT(customer_Segment))>1;
-- h) distinct customer gender in customer table 
SELECT gender,COUNT(*) AS gender_count
FROM customers
GROUP BY gender
ORDER BY gender_count DESC; 
-- i) inspecting whitespaces and capitailsation inconsistency in gender in customers table 
SELECT gender,COUNT(*) AS gender_count
FROM customers
WHERE gender<> TRIM(gender)
GROUP BY gender;
SELECT LOWER(gender) AS standardised_gender,COUNT(DISTINCT gender) AS distinct_variations
FROM customers
GROUP BY LOWER(gender)
HAVING COUNT(DISTINCT gender)>1;
-- j) Identify different cuisine categories with their frequencies,unexpected or invalid category labels,spelling inconsistencies and whitespace
SELECT cuisine_type,COUNT(*) AS count FROM restaurants
GROUP BY cuisine_type
ORDER BY count DESC;
SELECT cuisine_type,COUNT(*) AS count_cuisine_type
FROM restaurants
WHERE cuisine_type <> TRIM(cuisine_type)
GROUP BY cuisine_type;
SELECT LOWER(cuisine_type) AS standardised_cuisine,COUNT(DISTINCT cuisine_type) AS distinct_variations
FROM restaurants 
GROUP BY LOWER(cuisine_type)
HAVING COUNT(DISTINCT (cuisine_type))>1; 
-- k) check distinct city along with its occurrence in riders table 
SELECT city,COUNT(*) AS count
FROM riders 
GROUP BY city
ORDER BY count DESC;
-- l) checking whitespace and spelling inconsitency of city in riders table
SELECT city,COUNT(*) AS count_cuisine_type
FROM riders
WHERE city <> TRIM(city)
GROUP BY city;
SELECT LOWER(city) AS standardised_city,COUNT(DISTINCT city) AS distinct_variations
FROM riders 
GROUP BY LOWER(city)
HAVING COUNT(DISTINCT (city))>1; 
-- m) identifying vegicle_type in riders table 
SELECT vehicle_type, COUNT(*) AS count
FROM riders
GROUP BY vehicle_type
ORDER BY count DESC;
-- n) checking whitespace and spelling inconsistency in riders table 
SELECT vehicle_type,COUNT(*) AS count_cuisine_type
FROM riders
WHERE vehicle_type <> TRIM(vehicle_type)
GROUP BY vehicle_type;
SELECT LOWER(vehicle_type) AS standardised_vehicle_type,COUNT(DISTINCT vehicle_type) AS distinct_variations
FROM riders 
GROUP BY LOWER(vehicle_type)
HAVING COUNT(DISTINCT (vehicle_type))>1;
-- o) checking rider status and its frequency in riders table 
SELECT status,COUNT(*) AS count
FROM riders
GROUP BY status
ORDER BY count DESC; 
-- p) checking whitespace and spelling inconsistency for rider status in riders table 
SELECT status,COUNT(*) AS count_status
FROM riders
WHERE status <> TRIM(status)
GROUP BY status;
SELECT LOWER(status) AS standardised_status,COUNT(DISTINCT status) AS distinct_variations
FROM riders 
GROUP BY LOWER(status)
HAVING COUNT(DISTINCT (status))>1;
-- q) checking order status and their frequencies 
SELECT order_status,COUNT(*) AS count
FROM orders
GROUP BY order_status
ORDER BY count DESC; 
-- r) whitespace check and spelling inconsistency 
 SELECT order_status,COUNT(*) AS count_order_status
FROM orders
WHERE order_status <> TRIM(order_status)
GROUP BY order_status;
SELECT LOWER(order_status) AS standardised_order_status,COUNT(DISTINCT order_status) AS distinct_variations
FROM orders 
GROUP BY LOWER(order_status)
HAVING COUNT(DISTINCT (order_status))>1;
-- s) examine order cancellation reason 
SELECT  cancellation_reason,COUNT(*) AS count FROM orders
GROUP BY cancellation_reason 
ORDER BY  count DESC;
-- t) checking 3750 N/A is literal string or actual NULL also exists?
SELECT cancellation_reason FROM orders
GROUP BY cancellation_reason
HAVING cancellation_reason IS  NULL; 
-- u) checking whitespace and spelling inconsistency for cancellation reason in orders table 
SELECT cancellation_reason,COUNT(*) AS count_cancellation_reason
FROM orders
WHERE cancellation_reason<> TRIM(cancellation_reason)
GROUP BY cancellation_reason;
SELECT LOWER(cancellation_reason) AS standardised_cancellation_reason,COUNT(DISTINCT(cancellation_reason)) AS distinct_variations
FROM orders
GROUP BY LOWER(cancellation_reason)
HAVING COUNT(DISTINCT(cancellation_reason))>1;
-- v) checking distinct items in order items 
SELECT item_name,COUNT(*) AS count FROM order_items
GROUP BY item_name
ORDER BY count DESC;
-- w) whitespace check and spelling onconsistency for items in order_items table 
SELECT item_name,COUNT(*) AS count_item_name
FROM order_items
WHERE item_name<> TRIM(item_name)
GROUP BY item_name;
SELECT LOWER(item_name) AS standardised_item_name,COUNT(DISTINCT(item_name)) AS distinct_variations
FROM order_items
GROUP BY LOWER(item_name)
HAVING COUNT(DISTINCT(item_name))>1;
-- checking category in order items table 
SELECT category,COUNT(*) AS count FROM order_items 
GROUP BY category 
ORDER BY count DESC; 
-- whitespace check and spelling inconsitency for category from order_items 
SELECT category,COUNT(*) AS count_category
FROM order_items
WHERE category<> TRIM(category)
GROUP BY category;
SELECT LOWER(category) AS standardised_category,COUNT(DISTINCT(category)) AS distinct_variations
FROM order_items
GROUP BY LOWER(category)
HAVING COUNT(DISTINCT(category))>1;
-- checking traffic levels and their frequencies in deliveries 
SELECT traffic_level,COUNT(*) AS count FROM deliveries
GROUP BY traffic_level
ORDER BY count DESC;
-- whitespace check and spelling inconsistency from deliveries for traffic_level 
SELECT traffic_level,COUNT(*) AS count_traffic_level
FROM deliveries
WHERE traffic_level <> TRIM(traffic_level)
GROUP BY traffic_level;
SELECT LOWER(traffic_level) AS standardised_trafic_level ,COUNT(DISTINCT(traffic_level)) AS distinct_variations
FROM deliveries
GROUP BY LOWER(traffic_level)
HAVING COUNT(DISTINCT(traffic_level))>1;
-- checking weather condition and their frequencies in deliveries 
SELECT weather_condition,COUNT(*) AS count FROM deliveries
GROUP BY weather_condition
ORDER BY count DESC;
-- whitespace and spelling inconsistency of weathe rcondition from deliveries 
SELECT weather_condition,COUNT(*) AS count_weather_condition
FROM deliveries
WHERE weather_condition <> TRIM(weather_condition)
GROUP BY weather_condition;
SELECT LOWER(weather_condition) AS standardised_weather_condition ,COUNT(DISTINCT(weather_condition)) AS distinct_variations
FROM deliveries
GROUP BY LOWER(weather_condition)
HAVING COUNT(DISTINCT(weather_condition))>1;
-- chekcing sla status from deliveries
SELECT sla_status,COUNT(*) AS count FROM deliveries
GROUP BY sla_status
ORDER BY count DESC;
-- whitespace check and spelling inconsitency of sla_status from deliveries
SELECT sla_status,COUNT(*) AS count_sla_status
FROM deliveries
WHERE sla_status <> TRIM(sla_status)
GROUP BY sla_status;
SELECT LOWER(sla_status) AS standardised_sla_status ,COUNT(DISTINCT(sla_status)) AS distinct_variations
FROM deliveries
GROUP BY LOWER(sla_status)
HAVING COUNT(DISTINCT(sla_status))>1;
-- checking distinct payment methods and its frequencies from payments 
SELECT payment_method,COUNT(*) AS count FROM payments 
GROUP BY payment_method
ORDER BY count DESC; 
-- whitespace check and spelling inconsitency of payment_method from payments  
SELECT payment_method,COUNT(*) AS count_payment_method
FROM payments
WHERE payment_method <> TRIM(payment_method)
GROUP BY payment_method;
SELECT LOWER(payment_method) AS standardised_payment_method ,COUNT(DISTINCT(payment_method)) AS distinct_variations
FROM payments
GROUP BY LOWER(payment_method)
HAVING COUNT(DISTINCT(payment_method))>1;
-- checking distinct payment status
SELECT payment_status,COUNT(*) AS count 
FROM payments 
GROUP BY payment_status
ORDER BY count DESC;
-- whitespace and spelling inconsistency of payment_status from payments 
SELECT payment_status,COUNT(*) AS count_payment_status
FROM payments
WHERE payment_status <> TRIM(payment_status)
GROUP BY payment_status;
SELECT LOWER(payment_status) AS standardised_payment_status ,COUNT(DISTINCT(payment_status)) AS distinct_variations
FROM payments
GROUP BY LOWER(payment_status)
HAVING COUNT(DISTINCT(payment_status))>1; 

-- Numerical Data Cleaning
-- Determine whether restaurant ratings fall within the valid range of 1–5.
SELECT MAX(rating) AS max_rating,MIN(rating)AS min_rating,AVG(rating)AS avg_rating,SUM(rating<1) AS below_1_count,SUM(rating>5) AS above_5_count,SUM(rating=0) AS 0_count
FROM restaurants;
-- investigate the restaurant pricing column.
SELECT MIN(cost_for_two) AS min_cost,MAX(cost_for_two) AS max_cost,AVG(cost_for_two) AS avg_cost,SUM(cost_for_two=0) AS zero_count,SUM(cost_for_two<0) AS neg_count
FROM restaurants; 
-- investigate commission rate in restaurants table
SELECT MIN(commission_rate) AS min_commission_rate,MAX(commission_rate) AS max_commission_rate,AVG(commission_rate) AS avg_commission_rate,
SUM(commission_rate=0) AS zero_count,SUM(commission_rate<0) AS neg_count,SUM(commission_rate>100) AS above_100_count 
FROM restaurants;
-- Determine whether riders ratings fall within the valid range of 1–5.
SELECT MAX(rating) AS max_rating,MIN(rating)AS min_rating,AVG(rating)AS avg_rating,SUM(rating<1) AS below_1_count,SUM(rating>5) AS above_5_count,SUM(rating=0) AS 0_count
FROM riders;
-- investigate subtotal_amount in orders table
SELECT MIN(subtotal_amount) AS min_subtotal_amt, MAX(subtotal_amount) AS max_subtotal_amt,AVG(subtotal_amount) AS avg_subtotal_amount,SUM(subtotal_amount=0) AS zero_count,SUM(subtotal_amount<0) AS neg_count
FROM orders; 
-- investigate discount amount in orders table 
SELECT MIN(discount_amount) AS min_discount_cost,MAX(discount_amount) AS max_discount_cost,AVG(discount_amount) AS avg_discount_cost,SUM(discount_amount=0) AS zero_discount_count,SUM(discount_amount<0) AS neg_discount_count,
SUM(discount_amount> subtotal_amount) AS discount_greater_than_subtotal_amt
FROM orders; 
-- investogate delivery fee in orders table 
SELECT MIN(delivery_fee) AS min_dlivery_fee, MAX(delivery_fee) AS max_delivery_fee,AVG(delivery_fee) AS avg_delivery_fee,SUM(delivery_fee=0) AS zero_delivery_fee_count,SUM(delivery_fee<0) AS neg_delivery_fee_count
FROM orders; 
-- investigate platform fee in orders table 
SELECT MIN(platform_fee) AS min_platform_fee, MAX(platform_fee) AS max_platform_fee,AVG(platform_fee) AS avg_platform_fee,SUM(platform_fee=0) AS zero_platform_fee_count,SUM(platform_fee<0) AS neg_platform_fee_count
FROM orders;
-- investigate tax amount in orders table 
SELECT MIN(tax_amount) AS min_tax_amt, MAX(tax_amount) AS max_tax_amt,AVG(tax_amount) AS avg_tax_amount,SUM(tax_amount=0) AS zero_count,SUM(tax_amount<0) AS neg_count,
SUM(tax_amount> subtotal_amount) AS tax_greater_than_subtotal_amt
FROM orders;
-- investigate total amount in orders table
 SELECT MIN(total_amount) AS min_total_amt, MAX(total_amount) AS max_total_amt,AVG(total_amount) AS avg_total_amount,SUM(total_amount=0) AS zero_count,SUM(total_amount<0) AS neg_count
FROM orders;
-- investigate quantity in order items table 
SELECT MIN(quantity) AS min_quantity,MAX(quantity) AS max_quantity,AVG(quantity) AS avg_quantity,SUM(quantity=0) AS zero_quantity_count,SUM(quantity<0) AS neg_quantity_count
FROM order_items; 
-- investigate unit price in order items table 
SELECT MIN(unit_price) AS min_unit_price,MAX(unit_price) AS max_unit_price,AVG(unit_price) AS avg_unit_price,SUM(unit_price=0) AS zero_unit_price_count,SUM(unit_price<0) AS neg_unit_price_count
FROM order_items; 
-- investigate total price in order items table 
SELECT MIN(total_price) AS min_total_price,MAX(total_price) AS max_total_price,AVG(total_price) AS avg_total_price,SUM(total_price=0) AS zero_total_price_count,SUM(total_price<0) AS neg_total_price_count
FROM order_items; 
-- investigate estimated delivery min in deliveries table 
SELECT MIN(estimated_delivery_mins) AS min_estimated_delivery_mins,MAX(estimated_delivery_mins) AS max_estimated_delivery_mins,AVG(estimated_delivery_mins) AS avg_estimated_delivery_mins,SUM(estimated_delivery_mins=0) AS zero_estimated_delivery_mins_count,SUM(estimated_delivery_mins<0) AS neg_estimated_delivery_mins_count,
SUM(estimated_delivery_mins>180) AS estimated_delivery_more_than_180min
FROM deliveries; 
-- investigate actual delivery mins in deliveries table 
SELECT MIN(actual_delivery_mins) AS min_actual_delivery_mins,MAX(actual_delivery_mins) AS max_actual_delivery_mins,AVG(actual_delivery_mins) AS avg_actual_delivery_mins,SUM(actual_delivery_mins=0) AS zero_actual_delivery_mins_count,SUM(actual_delivery_mins<0) AS neg_actual_delivery_mins_count,
SUM(actual_delivery_mins>180) AS actual_delivery_more_than_180min
FROM deliveries; 
-- investigate distnace_km in deliveries table 
SELECT MIN(distance_km) AS min_distance_km,MAX(distance_km) AS max_distance_km,AVG(distance_km) AS avg_distance_km,SUM(distance_km=0) AS zero_distance_km_count,SUM(distance_km<0) AS neg_distance_km_count,
SUM(distance_km>100) AS distance_km_more_than_100km
FROM deliveries; 
-- investigate delivery rate in deliveries table 
SELECT MIN(delivery_rating) AS min_delivery_rating, MAX(delivery_rating) AS max_delivery_rating,AVG(delivery_rating) AS avg_delivery_rating,SUM(delivery_rating<1) AS below_1_delivery_rating_count,SUM(delivery_rating>5) AS abobe_5_delivery_rating_count,
SUM(delivery_rating=0) AS zero_delivery_ratings_count
FROM deliveries;
-- investigate amount paid in payments table 
SELECT MIN(amount_paid) AS min_amount_paid,MAX(amount_paid) AS max_amount_paid,AVG(amount_paid) AS avg_amount_paid,SUM(amount_paid=0) AS zero_amount_paid_count,SUM(amount_paid<0) AS neg_amount_paid_count,
SUM(amount_paid>10000) AS amount_paid_more_than_10000
FROM payments; 
-- estaurant commission analysis 
SELECT COUNT(*) AS count, MIN(hypothetical_commission) AS min, MAX(hypothetical_commission) AS max, AVG(hypothetical_commission) AS avg FROM(
SELECT o.order_id,r.restaurant_id,o.subtotal_amount,o.discount_amount,r.commission_rate,o.subtotal_amount * r.commission_rate AS hypothetical_commission 
FROM orders o
JOIN restaurants r ON
	o.restaurant_id=r.restaurant_id) AS commission_data;
-- compare commission before and after discounts  
SELECT COUNT(*) AS count,AVG(commission_before_discount) AS avg_before_discount,AVG(commission_after_discount) AS avg_after_discount,SUM(commission_before_discount) AS sum_before_discount,SUM(commission_after_discount) AS sum_after_discount,SUM(difference) FROM(
SELECT o.subtotal_amount*r.commission_rate AS commission_before_discount,(o.subtotal_amount - o.discount_amount) * r.commission_rate AS commission_after_discount,((o.subtotal_amount - o.discount_amount) * r.commission_rate)-(o.subtotal_amount * r.commission_rate) AS difference
FROM orders o
JOIN restaurants r ON 
	o.restaurant_id=r.restaurant_id) AS commission_rate;
-- Delivery records and rider assignment 
SELECT o.order_id,o.rider_id,d.rider_id 
FROM orders o
JOIN  deliveries d ON
	o.order_id=d.order_id
WHERE o.rider_id<>d.rider_id;
/*
RIDER ASSIGNMENT VALIDATION

Compared rider_id between orders and deliveries
using order_id as the joining key.

Result:
- Delivery records checked: 3,878
- Rider ID mismatches: 0

Decision:
No corrections required.
Rider assignments are consistent across both tables
for all orders with delivery records.
*/
-- Order, payment and delivery status consistency
SELECT o.order_id,o.order_status,d.sla_status,d.actual_delivery_mins,d.estimated_delivery_mins
FROM orders o
JOIN deliveries d ON 
	o.order_id=d.order_id;
-- 
SELECT COUNT(*) AS no_of_mismatches,MIN(delay) AS min_delay,
MAX(delay) AS max_delay,AVG(delay) AS avg_delay,SUM(delay=15) AS delay_equal_15 FROM(
SELECT order_id,sla_status,actual_delivery_mins,estimated_delivery_mins,
	CASE 
		WHEN actual_delivery_mins<= estimated_delivery_mins
			THEN 'On-Time'
		WHEN actual_delivery_mins>estimated_delivery_mins+3 AND actual_delivery_mins-estimated_delivery_mins<=15
			THEN 'Minor Delay (<15m)'
		WHEN actual_delivery_mins>estimated_delivery_mins+15 AND actual_delivery_mins-estimated_delivery_mins>15
			THEN 'Severe Breach (>15m)'
	END AS calculated_sla_status,(actual_delivery_mins-estimated_delivery_mins) AS delay
FROM deliveries) AS sla_comparison
WHERE sla_status<>calculated_sla_status;
/*
SLA STATUS VALIDATION

Initial validation using a strict estimated-time comparison
identified 690 apparent mismatches.

Further investigation showed:
- All 690 records had delays between 1 and 3 minutes.
- Average delay was 2.0464 minutes.
- Maximum delay was 3 minutes.

After applying a 3-minute grace period:
- SLA mismatches: 0
- All 3,878 delivery records matched the existing SLA status.

DECISION:
No changes were made to the original SLA labels.
The dataset appears to use a 3-minute grace period.
This rule is inferred from the data and is not independently
confirmed by business documentation.
*/
-- Order status and delivery records 
SELECT COUNT(*) AS count,o.order_status 
FROM orders o 
JOIN deliveries d ON 
	o.order_id=d.order_id
GROUP BY o.order_status
ORDER BY count DESC;
/*
ORDER STATUS VS DELIVERY RECORD VALIDATION

- All 3,750 Delivered orders have delivery records.
- All 128 Refunded orders have delivery records.
- None of the 322 Cancelled orders have delivery records.

DECISION:
The relationship between order status and delivery
record existence is consistent. No modifications required.
*/
-- Duplicate Validation 
-- customers table 
SELECT
    customer_name,
    email,
    phone,
    city,
    signup_date,
    customer_segment,
    gender,
    COUNT(*) AS occurrence_count
FROM customers
GROUP BY
    customer_name,
    email,
    phone,
    city,
    signup_date,
    customer_segment,
    gender
HAVING COUNT(*) > 1;
-- restaurants table 
SELECT
    restaurant_name, city, cuisine_type, rating,
    cost_for_two, commission_rate, is_exclusive,
    COUNT(*) AS occurrence_count
FROM restaurants
GROUP BY
    restaurant_name, city, cuisine_type, rating,
    cost_for_two, commission_rate, is_exclusive
HAVING COUNT(*) > 1;
-- riders table 
SELECT
    rider_name, city, vehicle_type, rating,
    joining_date, status,
    COUNT(*) AS occurrence_count
FROM riders
GROUP BY
    rider_name, city, vehicle_type, rating,
    joining_date, status
HAVING COUNT(*) > 1;
-- orders table 
SELECT
    customer_id, restaurant_id, rider_id,
    order_date, order_time, order_timestamp,
    order_status, subtotal_amount, discount_amount,
    delivery_fee, platform_fee, tax_amount,
    total_amount, cancellation_reason,
    COUNT(*) AS occurrence_count
FROM orders
GROUP BY
    customer_id, restaurant_id, rider_id,
    order_date, order_time, order_timestamp,
    order_status, subtotal_amount, discount_amount,
    delivery_fee, platform_fee, tax_amount,
    total_amount, cancellation_reason
HAVING COUNT(*) > 1;
-- order items
SELECT
    order_id, item_name, category, quantity,
    unit_price, total_price,
    COUNT(*) AS occurrence_count
FROM order_items
GROUP BY
    order_id, item_name, category, quantity,
    unit_price, total_price
HAVING COUNT(*) > 1;
-- deliveries table 
SELECT
    order_id, rider_id, estimated_delivery_mins,
    actual_delivery_mins, distance_km, traffic_level,
    weather_condition, delivery_rating, sla_status,
    pickup_timestamp, delivery_timestamp,
    COUNT(*) AS occurrence_count
FROM deliveries
GROUP BY
    order_id, rider_id, estimated_delivery_mins,
    actual_delivery_mins, distance_km, traffic_level,
    weather_condition, delivery_rating, sla_status,
    pickup_timestamp, delivery_timestamp
HAVING COUNT(*) > 1;
-- payment table 
SELECT
    order_id, payment_method, payment_status,
    amount_paid, payment_timestamp,
    COUNT(*) AS occurrence_count
FROM payments
GROUP BY
    order_id, payment_method, payment_status,
    amount_paid, payment_timestamp
HAVING COUNT(*) > 1;
/*
 MISSING VALUES AND DUPLICATE HANDLING

1. No NULL or empty-string values were identified
   across the seven tables.

2. No orders were found without corresponding
   order_items or payment records.

3. Primary key uniqueness checks passed.

4. No duplicate order IDs were identified in
   deliveries or payments.

5. Exact duplicate record checks returned no
   results across all seven tables.

DECISION:
No missing records or exact duplicate records
requiring correction were identified.

No records were deleted or modified.
*/ 
-- Data Transformation and Standardisation 
DESCRIBE customers;
DESCRIBE restaurants;
DESCRIBE riders;
DESCRIBE orders;
DESCRIBE order_items;
DESCRIBE deliveries;
DESCRIBE payments;
-- check existing date format of order time can be converted to valid format in orders table 
SELECT SUM(converted_date IS NULL) FROM(
SELECT
    order_date,
    STR_TO_DATE(order_date, '%Y-%m-%d') AS converted_date
FROM orders) AS date_check; 
-- check existing format of order time can be converted in valid format  in orders table 
SELECT SUM(converted_time IS NULL) FROM(
SELECT
    order_time,
    STR_TO_DATE(order_time, '%H:%i:%s') AS converted_time
FROM orders) AS time_check; 
-- check existing format of order timestamp can be converted to valid format in orders table 
SELECT SUM(converted_timestamp IS NULL) FROM(
SELECT
    order_timestamp,
    STR_TO_DATE(order_timestamp, '%Y-%m-%d %H:%i:%s') AS converted_timestamp
FROM orders) AS timestamp_check; 
-- check existing format of signup_date can be converted to valid format in customers table 
SELECT SUM(converted_date IS NULL) FROM(
SELECT
    signup_date,
    STR_TO_DATE(signup_date, '%Y-%m-%d') AS converted_date
FROM customers) AS date_check;
-- check existing format of joining date can be converted to valid format in riders table 
SELECT SUM(converted_date IS NULL) FROM(
SELECT
    joining_date,
    STR_TO_DATE(joining_date, '%Y-%m-%d') AS converted_date
FROM riders) AS date_check; 
-- check existing format of pickup-time can be converted to valid format in deliveries 
SELECT SUM(converted_timestamp IS NULL) FROM(
SELECT
    pickup_timestamp,
    STR_TO_DATE(pickup_timestamp, '%Y-%m-%d %H:%i:%s') AS converted_timestamp
FROM deliveries) AS timestamp_check;
-- check existing format of delivery_timestamp can be converted to valid format in deliveries 
SELECT SUM(converted_timestamp IS NULL) FROM(
SELECT
    delivery_timestamp,
    STR_TO_DATE(delivery_timestamp, '%Y-%m-%d %H:%i:%s') AS converted_timestamp
FROM deliveries) AS timestamp_check; 
-- check existing format of payment timestamp can be converted to valid format in payments table 
SELECT SUM(converted_timestamp IS NULL) FROM(
SELECT
    payment_timestamp,
    STR_TO_DATE(payment_timestamp, '%Y-%m-%d %H:%i:%s') AS converted_timestamp
FROM payments) AS timestamp_check;  
-- Convert customers.signup_date  
ALTER TABLE customers
MODIFY COLUMN signup_date DATE;
-- Convert riders.joining_date
ALTER TABLE riders
MODIFY COLUMN joining_date DATE; 
-- Convert orders.order_date
ALTER TABLE orders
MODIFY COLUMN order_date DATE;  
-- Convert orders.order_time
ALTER TABLE orders
MODIFY COLUMN order_time TIME;
-- Convert orders.order_timestamp
ALTER TABLE orders
MODIFY COLUMN order_timestamp DATETIME; 
-- Convert deliveries.pickup_timestamp
ALTER TABLE deliveries
MODIFY COLUMN pickup_timestamp DATETIME;
-- Convert deliveries.delivery_timestamp
ALTER TABLE deliveries
MODIFY COLUMN delivery_timestamp DATETIME;
-- Convert payments.payment_timestamp
ALTER TABLE payments
MODIFY COLUMN payment_timestamp DATETIME;
DESCRIBE payments;
-- count of rows of each table 
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM riders;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM deliveries;
SELECT COUNT(*) FROM payments; 
-- Verify date/time ranges
SELECT
    MIN(order_date) AS earliest_order_date,
    MAX(order_date) AS latest_order_date,
    MIN(order_time) AS earliest_order_time,
    MAX(order_time) AS latest_order_time,
    MIN(order_timestamp) AS earliest_order_timestamp,
    MAX(order_timestamp) AS latest_order_timestamp
FROM orders; 
-- Verify customers.signup_date
SELECT
    MIN(joining_date) AS earliest_joining_date,
    MAX(joining_date) AS latest_joining_date
FROM riders;
-- Verify deliveries timestamps 
SELECT
    MIN(pickup_timestamp) AS earliest_pickup,
    MAX(pickup_timestamp) AS latest_pickup,
    MIN(delivery_timestamp) AS earliest_delivery,
    MAX(delivery_timestamp) AS latest_delivery
FROM deliveries;
-- Verify payments.payment_timestamp
SELECT
    MIN(payment_timestamp) AS earliest_payment,
    MAX(payment_timestamp) AS latest_payment
FROM payments; 
-- Final post cleaning verification 
-- verify final row count 
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM riders;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM deliveries;
SELECT COUNT(*) FROM payments; 
SELECT COUNT(*) FROM order_items;
SELECT COUNT(*) FROM restaurants;
-- verify primary key uniqueness
-- a) customers table 
SELECT COUNT(*) AS total_records,COUNT(DISTINCT(customer_id)) AS distinct_customerid_count,SUM(customer_id is NULL)
FROM customers;
-- b) restaurants table 
SELECT COUNT(*) AS total_records,COUNT(DISTINCT(restaurant_id)) AS distinct_restaurantid_count,SUM(restaurant_id is NULL)
FROM restaurants;
-- c)riders table 
SELECT COUNT(*) AS total_records,COUNT(DISTINCT(rider_id)) AS distinct_riderid_count,SUM(rider_id is NULL)
FROM riders;
-- d) orders table 
SELECT COUNT(*) AS total_records,COUNT(DISTINCT(order_id)) AS distinct_orderid_count,SUM(order_id is NULL)
FROM orders;  
-- e) order_items table 
SELECT COUNT(*) AS total_records,COUNT(DISTINCT(order_item_id)) AS distinct_orderitemid_count,SUM(order_item_id is NULL)
FROM order_items;
-- f) deliveries table 
SELECT COUNT(*) AS total_records,COUNT(DISTINCT(delivery_id)) AS distinct_deliveryid_count,SUM(delivery_id is NULL)
FROM deliveries; 
-- g) payment table 
SELECT COUNT(*) AS total_records,COUNT(DISTINCT(payment_id)) AS distinct_paymentid_count,SUM(payment_id is NULL)
FROM payments;
-- Verify foreign key relationships 
-- a) orders.customer_id → customers.customer_id.
SELECT COUNT(o.customer_id)
FROM orders o
LEFT JOIN customers c ON 
	o.customer_id=c.customer_id
WHERE c.customer_id IS NULL;
-- orders.restaurant_id → restaurants.restaurant_id
SELECT COUNT(o.restaurant_id)
FROM orders o
LEFT JOIN restaurants r ON 
	o.restaurant_id=r.restaurant_id
WHERE r.restaurant_id IS NULL;
-- orders.rider_id → riders.rider_id
SELECT COUNT(o.rider_id)
FROM orders o
LEFT JOIN riders r ON 
	o.rider_id=r.rider_id
WHERE r.rider_id IS NULL AND o.rider_id<> 'UNASSIGNED';
-- order_items.order_id → orders.order_id
SELECT COUNT(oi.order_id)
FROM order_items oi
LEFT JOIN orders o ON 
	oi.order_id=o.order_id
WHERE o.order_id IS NULL; 
-- deliveries.order_id → orders.order_id
SELECT COUNT(d.order_id)
FROM deliveries d
LEFT JOIN orders o ON 
	d.order_id=o.order_id
WHERE o.order_id IS NULL;
-- deliveries.rider_id → riders.rider_id
SELECT COUNT(d.rider_id)
FROM deliveries d
LEFT JOIN riders r ON 
	d.rider_id=r.rider_id
WHERE r.rider_id IS NULL;  
-- payments.order_id → orders.order_id
SELECT COUNT(p.order_id)
FROM payments p
LEFT JOIN orders o ON 
	p.order_id=o.order_id
WHERE o.order_id IS NULL; 
-- reverify order.total_amount reconcillation  
SELECT SUM(difference<>0) FROM 
(SELECT total_amount, (subtotal_amount-discount_amount+delivery_fee+platform_fee+tax_amount) AS calculated_total_amt,
((subtotal_amount-discount_amount+delivery_fee+platform_fee+tax_amount)- (total_amount)) AS difference
FROM orders o)AS total_amt_reconcillation_check;
-- ReVerify order_items.total_price
SELECT SUM(diff<>0) FROM
(SELECT total_price,(quantity*unit_price) AS calculated_total_price,((quantity*unit_price))-(total_price) AS diff
FROM  order_items) AS total_price_recheck;
-- ReVerify payments.amount_paid against orders.total_amount
SELECT SUM(diff<>0) FROM(
SELECT o.total_amount,p.amount_paid,((p.amount_paid) -(o.total_amount)) AS diff
FROM orders o
JOIN payments p ON 
	o.order_id=p.order_id) AS recheck;
-- NULL verification across table of orders 
SELECT SUM(order_id IS NULL) AS order_id_null_count,
SUM(customer_id IS NULL) AS customer_id_null_count,
SUM(restaurant_id IS NULL) AS rest_id_null_count,
SUM(rider_id IS NULL) AS rider_id_null_count,
SUM(order_date IS NULL) AS order_date_null_count,
SUM(order_time IS NULL) AS order_time_null_count,
SUM(order_timestamp IS NULL) AS ordertimestamp_null_count,
SUM(order_status IS NULL) AS order_status_null_count,
SUM(subtotal_amount IS NULL) AS subtotal_null_count,
SUM(discount_amount IS NULL) AS discount_amt_null_count,
SUM(delivery_fee IS NULL) AS delivery_fee_null_count,
SUM(platform_fee IS NULL) AS platform_fee_null_count,
SUM(tax_amount IS NULL) AS tax_amt_null_count,
SUM(total_amount IS NULL) AS total_amt_null_count,
SUM(cancellation_reason IS NULL) AS cancellation_reason_null_count
FROM orders;
-- NULL verification across table of customers
SELECT
    SUM(customer_id IS NULL) AS customer_id_null,
    SUM(customer_name IS NULL) AS customer_name_null,
    SUM(email IS NULL) AS email_null,
    SUM(phone IS NULL) AS phone_null,
    SUM(city IS NULL) AS city_null,
    SUM(signup_date IS NULL) AS signup_date_null,
    SUM(customer_segment IS NULL) AS customer_segment_null,
    SUM(gender IS NULL) AS gender_null
FROM customers;
-- NULL verifucation across table of restaurants 
SELECT
    SUM(restaurant_id IS NULL) AS restaurant_id_null,
    SUM(restaurant_name IS NULL) AS restaurant_name_null,
    SUM(city IS NULL) AS city_null,
    SUM(cuisine_type IS NULL) AS cuisine_type_null,
    SUM(rating IS NULL) AS rating_null,
    SUM(cost_for_two IS NULL) AS cost_for_two_null,
    SUM(commission_rate IS NULL) AS commission_rate_null,
    SUM(is_exclusive IS NULL) AS is_exclusive_null
FROM restaurants;
-- NULL verification across table of riders
SELECT
    SUM(rider_id IS NULL) AS rider_id_null,
    SUM(rider_name IS NULL) AS rider_name_null,
    SUM(city IS NULL) AS city_null,
    SUM(vehicle_type IS NULL) AS vehicle_type_null,
    SUM(rating IS NULL) AS rating_null,
    SUM(joining_date IS NULL) AS joining_date_null,
    SUM(status IS NULL) AS status_null
FROM riders;
-- NULL verification across table of order_items 
SELECT
    SUM(order_item_id IS NULL) AS order_item_id_null,
    SUM(order_id IS NULL) AS order_id_null,
    SUM(item_name IS NULL) AS item_name_null,
    SUM(category IS NULL) AS category_null,
    SUM(quantity IS NULL) AS quantity_null,
    SUM(unit_price IS NULL) AS unit_price_null,
    SUM(total_price IS NULL) AS total_price_null
FROM order_items;
-- NULL verification across table of deliveries
SELECT
    SUM(delivery_id IS NULL) AS delivery_id_null,
    SUM(order_id IS NULL) AS order_id_null,
    SUM(rider_id IS NULL) AS rider_id_null,
    SUM(estimated_delivery_mins IS NULL) AS estimated_delivery_null,
    SUM(actual_delivery_mins IS NULL) AS actual_delivery_null,
    SUM(distance_km IS NULL) AS distance_null,
    SUM(traffic_level IS NULL) AS traffic_level_null,
    SUM(weather_condition IS NULL) AS weather_condition_null,
    SUM(delivery_rating IS NULL) AS delivery_rating_null,
    SUM(sla_status IS NULL) AS sla_status_null,
    SUM(pickup_timestamp IS NULL) AS pickup_timestamp_null,
    SUM(delivery_timestamp IS NULL) AS delivery_timestamp_null
FROM deliveries;
-- NULL verification across table of payments 
SELECT
    SUM(payment_id IS NULL) AS payment_id_null,
    SUM(order_id IS NULL) AS order_id_null,
    SUM(payment_method IS NULL) AS payment_method_null,
    SUM(payment_status IS NULL) AS payment_status_null,
    SUM(amount_paid IS NULL) AS amount_paid_null,
    SUM(payment_timestamp IS NULL) AS payment_timestamp_null
FROM payments;
 
    
    