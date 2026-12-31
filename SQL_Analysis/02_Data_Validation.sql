-- Check invalid customer id 
SELECT COUNT(*) AS invalid_customer_ids
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL; 
-- Check invalid  restaurant id 
SELECT COUNT(*) AS invalid_restaurant_ids
FROM orders o
LEFT JOIN restaurants r
    ON o.restaurant_id = r.restaurant_id
WHERE r.restaurant_id IS NULL;
-- Check invalid rider id 
SELECT COUNT(*) AS invalid_rider_ids
FROM orders o
LEFT JOIN riders r
    ON o.rider_id = r.rider_id
WHERE o.rider_id <> 'UNASSIGNED'
AND r.rider_id IS NULL;
-- Investigate missing delivery records
SELECT
    o.order_status,
    COUNT(*) AS orders_without_delivery
FROM orders o
LEFT JOIN deliveries d
    ON o.order_id = d.order_id
WHERE d.order_id IS NULL
GROUP BY o.order_status;
-- Check how many orders are unassigned 
SELECT
    COUNT(*) AS unassigned_orders
FROM orders
WHERE rider_id = 'UNASSIGNED';
-- Check duplicate order ids in deliveries 
SELECT order_id, COUNT(*) AS occurrences
FROM deliveries
GROUP BY order_id
HAVING COUNT(*) > 1;
-- Check duplicate order ids in payments 
SELECT order_id, COUNT(*) AS occurrences
FROM payments
GROUP BY order_id 
HAVING COUNT(*) > 1; 
-- Investigating unassigned orders 
SELECT
    order_status,
    COUNT(*) AS unassigned_orders
FROM orders
WHERE rider_id = 'UNASSIGNED'
GROUP BY order_status;
-- Overall distribution of order status 
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status;  
-- Total Order items having invalid order ids in orders table  
SELECT COUNT(*) AS invalid_order_ids
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;
-- Deliveries
SELECT COUNT(*) AS invalid_order_ids
FROM deliveries d
LEFT JOIN orders o
    ON d.order_id = o.order_id
WHERE o.order_id IS NULL;
-- From riders  
SELECT COUNT(*) AS invalid_rider_ids
FROM deliveries d
LEFT JOIN riders r
    ON d.rider_id = r.rider_id
WHERE r.rider_id IS NULL;
-- Payments 
SELECT COUNT(*) AS invalid_order_ids
FROM payments p
LEFT JOIN orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;
-- Payment and order consistency 
SELECT
    o.order_status,
    p.payment_status,
    COUNT(*) AS total_orders
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
GROUP BY
    o.order_status,
    p.payment_status
ORDER BY
    o.order_status,
    p.payment_status;
-- Order items consistency 
SELECT
    o.order_id,
    o.subtotal_amount,
    SUM(oi.total_price) AS calculated_subtotal
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    o.order_id,
    o.subtotal_amount
HAVING o.subtotal_amount <> SUM(oi.total_price);
-- order and order items correspondence 
SELECT COUNT(*) AS orders_without_items
FROM orders o
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL; 
-- investigate 37 failed-payment cancelled orders 
 SELECT
    o.order_id,
    o.order_status,
    o.total_amount,
    p.payment_status,
    p.amount_paid,
    p.payment_method
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'Cancelled'
AND p.payment_status = 'Pending';
-- 
SELECT
    o.order_status,
    p.payment_status,
    COUNT(*) AS total_orders
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'Cancelled'
GROUP BY
    o.order_status,
    p.payment_status;
--  
 SELECT COUNT(*) AS pending_cancelled_orders
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'Cancelled'
AND p.payment_status = 'Pending';
-- Numerical Validation
-- a) inspects numerical ranges 
SELECT
    MIN(subtotal_amount) AS min_subtotal,
    MAX(subtotal_amount) AS max_subtotal,
    MIN(discount_amount) AS min_discount,
    MAX(discount_amount) AS max_discount,
    MIN(delivery_fee) AS min_delivery_fee,
    MAX(delivery_fee) AS max_delivery_fee,
    MIN(total_amount) AS min_total,
    MAX(total_amount) AS max_total
FROM orders;
-- b) checking negative monetary values
SELECT
    SUM(subtotal_amount < 0) AS negative_subtotals,
    SUM(discount_amount < 0) AS negative_discounts,
    SUM(delivery_fee < 0) AS negative_delivery_fees,
    SUM(platform_fee < 0) AS negative_platform_fees,
    SUM(tax_amount < 0) AS negative_taxes,
    SUM(total_amount < 0) AS negative_total_amounts
FROM orders;
-- checking whether optimize table are mathematicallly consistent     
SELECT COUNT(*) AS inconsistent_order_totals
FROM orders
WHERE ABS(
    total_amount -
    (subtotal_amount - discount_amount
    + delivery_fee + platform_fee + tax_amount)
) > 0.01; 
-- Date and timestamp validation 
SELECT
    MIN(order_date) AS earliest_order_date,
    MAX(order_date) AS latest_order_date,
    MIN(order_time) AS earliest_order_time,
    MAX(order_time) AS latest_order_time,
    MIN(order_timestamp) AS earliest_order_timestamp,
    MAX(order_timestamp) AS latest_order_timestamp
FROM orders; 
-- check whether order timestamp matches the combo of order date and order time 
SELECT COUNT(*) AS mismatched_timestamps
FROM orders
WHERE STR_TO_DATE(order_timestamp, '%Y-%m-%d %H:%i:%s')
      <> STR_TO_DATE(
          CONCAT(order_date, ' ', order_time),
          '%Y-%m-%d %H:%i:%s'
      ); 
-- checking customers.signup_date 
SELECT
    MIN(signup_date) AS earliest_signup_date,
    MAX(signup_date) AS latest_signup_date,
    COUNT(*) AS total_customers
FROM customers; 
-- validation of riders.joining_date
SELECT
    MIN(joining_date) AS earliest_joining_date,
    MAX(joining_date) AS latest_joining_date,
    COUNT(*) AS total_riders
FROM riders; 
-- validate payments.payment_timestamp 
SELECT
    MIN(payment_timestamp) AS earliest_payment_timestamp,
    MAX(payment_timestamp) AS latest_payment_timestamp,
    COUNT(*) AS total_payments
FROM payments;
-- validate delivery timestamp 
SELECT
    MIN(pickup_timestamp) AS earliest_pickup,
    MAX(pickup_timestamp) AS latest_pickup,
    MIN(delivery_timestamp) AS earliest_delivery,
    MAX(delivery_timestamp) AS latest_delivery,
    COUNT(*) AS total_deliveries
FROM deliveries;
-- check pickup and delivery timestamp consistency 
SELECT COUNT(*) AS invalid_delivery_timestamps
FROM deliveries
WHERE STR_TO_DATE(pickup_timestamp, '%Y-%m-%d %H:%i:%s')
      IS NULL
   OR STR_TO_DATE(delivery_timestamp, '%Y-%m-%d %H:%i:%s')
      IS NULL
   OR STR_TO_DATE(delivery_timestamp, '%Y-%m-%d %H:%i:%s')
      < STR_TO_DATE(pickup_timestamp, '%Y-%m-%d %H:%i:%s');
-- categorisation of timestamps into 3 parts 
SELECT
    SUM(
        STR_TO_DATE(pickup_timestamp, '%Y-%m-%d %H:%i:%s') IS NULL
    ) AS invalid_pickup_timestamps,

    SUM(
        STR_TO_DATE(delivery_timestamp, '%Y-%m-%d %H:%i:%s') IS NULL
    ) AS invalid_delivery_timestamps,

    SUM(
        STR_TO_DATE(delivery_timestamp, '%Y-%m-%d %H:%i:%s')
        < STR_TO_DATE(pickup_timestamp, '%Y-%m-%d %H:%i:%s')
    ) AS delivery_before_pickup

FROM deliveries;
-- display 21 probelmatic records 
SELECT
    delivery_id,
    order_id,
    pickup_timestamp,
    delivery_timestamp,
    actual_delivery_mins,
    estimated_delivery_mins
FROM deliveries
WHERE STR_TO_DATE(delivery_timestamp, '%Y-%m-%d %H:%i:%s')
      < STR_TO_DATE(pickup_timestamp, '%Y-%m-%d %H:%i:%s')
ORDER BY pickup_timestamp;
-- compare actual duration with timestamp   duration 
SELECT
    COUNT(*) AS total_records,

    SUM(
        actual_delivery_mins <>
        TIMESTAMPDIFF(
            MINUTE,
            STR_TO_DATE(pickup_timestamp, '%Y-%m-%d %H:%i:%s'),
            STR_TO_DATE(delivery_timestamp, '%Y-%m-%d %H:%i:%s')
        )
    ) AS duration_mismatches

FROM deliveries;
 
SELECT
    MIN(actual_delivery_mins) AS min_actual_minutes,
    MAX(actual_delivery_mins) AS max_actual_minutes,
    MIN(
        TIMESTAMPDIFF(
            MINUTE,
            STR_TO_DATE(pickup_timestamp, '%Y-%m-%d %H:%i:%s'),
            STR_TO_DATE(delivery_timestamp, '%Y-%m-%d %H:%i:%s')
        )
    ) AS min_timestamp_minutes,
    MAX(
        TIMESTAMPDIFF(
            MINUTE,
            STR_TO_DATE(pickup_timestamp, '%Y-%m-%d %H:%i:%s'),
            STR_TO_DATE(delivery_timestamp, '%Y-%m-%d %H:%i:%s')
        )
    ) AS max_timestamp_minutes,
    AVG(actual_delivery_mins) AS avg_actual_minutes,
    AVG(
        TIMESTAMPDIFF(
            MINUTE,
            STR_TO_DATE(pickup_timestamp, '%Y-%m-%d %H:%i:%s'),
            STR_TO_DATE(delivery_timestamp, '%Y-%m-%d %H:%i:%s')
        )
    ) AS avg_timestamp_minutes
FROM deliveries;
-- inspect individual records 
SELECT
    delivery_id,
    actual_delivery_mins,
    TIMESTAMPDIFF(
        MINUTE,
        STR_TO_DATE(pickup_timestamp, '%Y-%m-%d %H:%i:%s'),
        STR_TO_DATE(delivery_timestamp, '%Y-%m-%d %H:%i:%s')
    ) AS timestamp_duration_mins,
    actual_delivery_mins -
    TIMESTAMPDIFF(
        MINUTE,
        STR_TO_DATE(pickup_timestamp, '%Y-%m-%d %H:%i:%s'),
        STR_TO_DATE(delivery_timestamp, '%Y-%m-%d %H:%i:%s')
    ) AS duration_difference
FROM deliveries
WHERE delivery_timestamp >= pickup_timestamp
ORDER BY delivery_id
LIMIT 10;
-- compare actual and estimated delivery times 
SELECT
    COUNT(*) AS total_deliveries,

    SUM(actual_delivery_mins < estimated_delivery_mins)
        AS below_estimated,

    SUM(actual_delivery_mins = estimated_delivery_mins)
        AS equal_to_estimated,

    SUM(actual_delivery_mins > estimated_delivery_mins)
        AS above_estimated,

    AVG(actual_delivery_mins) AS avg_actual,
    AVG(estimated_delivery_mins) AS avg_estimated

FROM deliveries;  
-- validate payment timestamp against order timestamp
SELECT COUNT(*) AS payments_before_orders
FROM payments p
JOIN orders o
    ON p.order_id = o.order_id
WHERE STR_TO_DATE(p.payment_timestamp, '%Y-%m-%d %H:%i:%s')
    < STR_TO_DATE(o.order_timestamp, '%Y-%m-%d %H:%i:%s'); 
-- missing dates and timestamp 
SELECT
    SUM(pickup_timestamp IS NULL OR TRIM(pickup_timestamp) = '')
        AS missing_pickup_timestamps,
    SUM(delivery_timestamp IS NULL OR TRIM(delivery_timestamp) = '')
        AS missing_delivery_timestamps
FROM deliveries; 


-- NULL checks across all elements 
SELECT
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_id,
    SUM(customer_id IS NULL OR TRIM(customer_id) = '') AS missing_customer_id,
    SUM(restaurant_id IS NULL OR TRIM(restaurant_id) = '') AS missing_restaurant_id,
    SUM(rider_id IS NULL OR TRIM(rider_id) = '') AS missing_rider_id,
    SUM(order_date IS NULL OR TRIM(order_date) = '') AS missing_order_date,
    SUM(order_time IS NULL OR TRIM(order_time) = '') AS missing_order_time,
    SUM(order_timestamp IS NULL OR TRIM(order_timestamp) = '') AS missing_order_timestamp,
    SUM(order_status IS NULL OR TRIM(order_status) = '') AS missing_order_status,
    SUM(subtotal_amount IS NULL) AS missing_subtotal,
    SUM(discount_amount IS NULL) AS missing_discount,
    SUM(delivery_fee IS NULL) AS missing_delivery_fee,
    SUM(platform_fee IS NULL) AS missing_platform_fee,
    SUM(tax_amount IS NULL) AS missing_tax,
    SUM(total_amount IS NULL) AS missing_total,
    SUM(cancellation_reason IS NULL OR TRIM(cancellation_reason) = '') AS missing_cancellation_reason
FROM orders; 
-- checking missimg values in payments 
SELECT
    SUM(payment_id IS NULL OR TRIM(payment_id) = '') AS missing_payment_id,
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_id,
    SUM(payment_method IS NULL OR TRIM(payment_method) = '') AS missing_payment_method,
    SUM(payment_status IS NULL OR TRIM(payment_status) = '') AS missing_payment_status,
    SUM(amount_paid IS NULL) AS missing_amount_paid,
    SUM(payment_timestamp IS NULL OR TRIM(payment_timestamp) = '') AS missing_payment_timestamp
FROM payments; 
-- checking missing values in customers 
SELECT
    SUM(customer_id IS NULL OR TRIM(customer_id) = '') AS missing_customer_id,
    SUM(customer_name IS NULL OR TRIM(customer_name) = '') AS missing_customer_name,
    SUM(email IS NULL OR TRIM(email) = '') AS missing_email,
    SUM(phone IS NULL OR TRIM(phone) = '') AS missing_phone,
    SUM(city IS NULL OR TRIM(city) = '') AS missing_city,
    SUM(signup_date IS NULL OR TRIM(signup_date) = '') AS missing_signup_date,
    SUM(customer_segment IS NULL OR TRIM(customer_segment) = '') AS missing_customer_segment,
    SUM(gender IS NULL OR TRIM(gender) = '') AS missing_gender
FROM customers;
-- missing values in restaurants 
SELECT
    SUM(restaurant_id IS NULL OR TRIM(restaurant_id) = '') AS missing_restaurant_id,
    SUM(restaurant_name IS NULL OR TRIM(restaurant_name) = '') AS missing_restaurant_name,
    SUM(city IS NULL OR TRIM(city) = '') AS missing_city,
    SUM(cuisine_type IS NULL OR TRIM(cuisine_type) = '') AS missing_cuisine_type,
    SUM(rating IS NULL) AS missing_rating,
    SUM(cost_for_two IS NULL) AS missing_cost_for_two,
    SUM(commission_rate IS NULL) AS missing_commission_rate,
    SUM(is_exclusive IS NULL) AS missing_is_exclusive
FROM restaurants; 
-- missing values for riders
SELECT
    SUM(rider_id IS NULL OR TRIM(rider_id) = '') AS missing_rider_id,
    SUM(rider_name IS NULL OR TRIM(rider_name) = '') AS missing_rider_name,
    SUM(city IS NULL OR TRIM(city) = '') AS missing_city,
    SUM(vehicle_type IS NULL OR TRIM(vehicle_type) = '') AS missing_vehicle_type,
    SUM(rating IS NULL) AS missing_rating,
    SUM(joining_date IS NULL OR TRIM(joining_date) = '') AS missing_joining_date,
    SUM(status IS NULL OR TRIM(status) = '') AS missing_status
FROM riders; 
-- mising values for order items 
SELECT
    SUM(order_item_id IS NULL OR TRIM(order_item_id) = '') AS missing_order_item_id,
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_id,
    SUM(item_name IS NULL OR TRIM(item_name) = '') AS missing_item_name,
    SUM(category IS NULL OR TRIM(category) = '') AS missing_category,
    SUM(quantity IS NULL) AS missing_quantity,
    SUM(unit_price IS NULL) AS missing_unit_price,
    SUM(total_price IS NULL) AS missing_total_price
FROM order_items;
-- missing values for deliveries
SELECT
    SUM(delivery_id IS NULL OR TRIM(delivery_id) = '') AS missing_delivery_id,
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_id,
    SUM(rider_id IS NULL OR TRIM(rider_id) = '') AS missing_rider_id,
    SUM(estimated_delivery_mins IS NULL) AS missing_estimated_mins,
    SUM(actual_delivery_mins IS NULL) AS missing_actual_mins,
    SUM(distance_km IS NULL) AS missing_distance,
    SUM(traffic_level IS NULL OR TRIM(traffic_level) = '') AS missing_traffic,
    SUM(weather_condition IS NULL OR TRIM(weather_condition) = '') AS missing_weather_condition,
    SUM(delivery_rating IS NULL) AS missing_delivery_rating,
    SUM(sla_status IS NULL OR TRIM(sla_status) = '') AS missing_sla_status,
    SUM(pickup_timestamp IS NULL OR TRIM(pickup_timestamp) = '') AS missing_pickup_timestamp,
    SUM(delivery_timestamp IS NULL OR TRIM(delivery_timestamp) = '') AS missing_delivery_timestamp
FROM deliveries;

-- Categorical value consistency 
-- a) distinct order status 
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC; 
-- b) check payment methods
SELECT
    payment_method,
    COUNT(*) AS total_payments
FROM payments
GROUP BY payment_method
ORDER BY total_payments DESC; 
-- check payment sttaus 
SELECT
    payment_status,
    COUNT(*) AS total_payments
FROM payments
GROUP BY payment_status
ORDER BY total_payments DESC;  
-- check rider vehicle type 
SELECT
    vehicle_type,
    COUNT(*) AS total_riders
FROM riders
GROUP BY vehicle_type
ORDER BY total_riders DESC; 
-- check rider status 
SELECT
    status,
    COUNT(*) AS total_riders
FROM riders
GROUP BY status
ORDER BY total_riders DESC;
--  check restaurant cuisine type
SELECT
    cuisine_type,
    COUNT(*) AS total_restaurants
FROM restaurants
GROUP BY cuisine_type
ORDER BY total_restaurants DESC; 
-- check is_exclusive
SELECT
    is_exclusive,
    COUNT(*) AS total_restaurants
FROM restaurants
GROUP BY is_exclusive;
-- check order item category 
SELECT
    category,
    COUNT(*) AS total_items
FROM order_items
GROUP BY category
ORDER BY total_items DESC;
-- check delievry traffic levels
SELECT
    traffic_level,
    COUNT(*) AS total_deliveries
FROM deliveries
GROUP BY traffic_level
ORDER BY total_deliveries DESC; 
-- check weather conditions 
SELECT
    weather_condition,
    COUNT(*) AS total_deliveries
FROM deliveries
GROUP BY weather_condition
ORDER BY total_deliveries DESC;   
-- check SLA status
SELECT
    sla_status,
    COUNT(*) AS total_deliveries
FROM deliveries
GROUP BY sla_status
ORDER BY total_deliveries DESC; 
-- check customer segments 
SELECT
    customer_segment,
    COUNT(*) AS total_customers
FROM customers
GROUP BY customer_segment
ORDER BY total_customers DESC; 
-- check customer gender 
SELECT
    gender,
    COUNT(*) AS total_customers
FROM customers
GROUP BY gender
ORDER BY total_customers DESC; 
-- check cancellation reasons
SELECT
    cancellation_reason,
    COUNT(*) AS total_orders
FROM orders
WHERE order_status = 'Cancelled'
GROUP BY cancellation_reason
ORDER BY total_orders DESC; 
-- checking customer cities 
SELECT
    city,
    COUNT(*) AS total_customers
FROM customers
GROUP BY city
ORDER BY total_customers DESC;
-- check restaurant city distribution 
SELECT
    city,
    COUNT(*) AS total_restaurants
FROM restaurants
GROUP BY city
ORDER BY total_restaurants DESC;
-- rider city distribution 
SELECT
    city,
    COUNT(*) AS total_riders
FROM riders
GROUP BY city
ORDER BY total_riders DESC; 
-- restaurants rating 
SELECT
    MIN(rating) AS min_rating,
    MAX(rating) AS max_rating,
    AVG(rating) AS avg_rating
FROM restaurants; 
-- riders rating 
SELECT
    MIN(rating) AS min_rating,
    MAX(rating) AS max_rating,
    AVG(rating) AS avg_rating
FROM riders;
-- order items quantity 
SELECT
    MIN(quantity) AS min_quantity,
    MAX(quantity) AS max_quantity,
    MIN(unit_price) AS min_unit_price,
    MAX(unit_price) AS max_unit_price,
    MIN(total_price) AS min_total_price,
    MAX(total_price) AS max_total_price
FROM order_items; 
-- delivery numerical values 
SELECT
    MIN(distance_km) AS min_distance,
    MAX(distance_km) AS max_distance,
    MIN(actual_delivery_mins) AS min_actual_mins,
    MAX(actual_delivery_mins) AS max_actual_mins,
    MIN(estimated_delivery_mins) AS min_estimated_mins,
    MAX(estimated_delivery_mins) AS max_estimated_mins
FROM deliveries; 
-- delivery ratings 
SELECT
    MIN(delivery_rating) AS min_rating,
    MAX(delivery_rating) AS max_rating,
    AVG(delivery_rating) AS avg_rating
FROM deliveries;  
-- restaurant cost and commission ranges
SELECT
    MIN(cost_for_two) AS min_cost,
    MAX(cost_for_two) AS max_cost,
    MIN(commission_rate) AS min_commission,
    MAX(commission_rate) AS max_commission
FROM restaurants; 
-- payment amount validation 
SELECT
    COUNT(*) AS total_payments,
    SUM(
        CASE
            WHEN p.amount_paid <> o.total_amount THEN 1
            ELSE 0
        END
    ) AS amount_mismatches
FROM payments p
JOIN orders o
    ON p.order_id = o.order_id; 
-- order item total reconcillation 
SELECT
    COUNT(*) AS total_items,
    SUM(
        CASE
            WHEN total_price <> quantity * unit_price THEN 1
            ELSE 0
        END
    ) AS mismatched_items
FROM order_items;