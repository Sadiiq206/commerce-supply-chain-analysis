SELECT 
    c.customer_state,
    COUNT(o.order_id) AS total_orders,
    ROUND(AVG(o.delivery_time_days)::numeric, 2) AS avg_delivery_days,
    ROUND(AVG(o.delivery_delay_days)::numeric, 2) AS avg_delay_days,
    ROUND(AVG(o.late_delivery_flag)::numeric * 100, 2) AS late_delivery_rate
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY late_delivery_rate DESC;

-- Total Revenue, Shipping and number of Orders.
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_order_items,
    ROUND(SUM(price), 2) AS total_product_revenue,
    ROUND(SUM(shipping_charges), 2) AS total_shipping_revenue,
    ROUND(SUM(price + shipping_charges), 2) AS total_total_revenue
FROM order_items;

-- Average order value
SELECT
    ROUND(SUM(price + shipping_charges) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM order_items;

-- 3. Top 10 products by revenue
SELECT
    product_id,
    COUNT(*) AS times_sold,
    ROUND(SUM(price), 2) AS product_revenue,
    ROUND(SUM(shipping_charges), 2) AS shipping_revenue,
    ROUND(SUM(price + shipping_charges), 2) AS total_revenue
FROM order_items
GROUP BY product_id
ORDER BY total_revenue DESC
LIMIT 10;

-- Top 10 sellers by revenue
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(price), 2) AS product_revenue,
    ROUND(SUM(shipping_charges), 2) AS shipping_revenue,
    ROUND(SUM(price + shipping_charges), 2) AS total_revenue
FROM order_items
GROUP BY seller_id
ORDER BY total_revenue DESC
LIMIT 10;

-- Orders with the highest total value
SELECT
    order_id,
    COUNT(*) AS total_items,
    ROUND(SUM(price), 2) AS product_total,
    ROUND(SUM(shipping_charges), 2) AS shipping_total,
    ROUND(SUM(price + shipping_charges), 2) AS order_total
FROM order_items
GROUP BY order_id
ORDER BY order_total DESC
LIMIT 10;

-- Shipping cost as a percentage of order value
SELECT
    order_id,
    ROUND(SUM(price), 2) AS product_total,
    ROUND(SUM(shipping_charges), 2) AS shipping_total,
    ROUND(
        SUM(shipping_charges) / NULLIF(SUM(price + shipping_charges), 0) * 100,
        2
    ) AS shipping_percent_of_total
FROM order_items
GROUP BY order_id
ORDER BY shipping_percent_of_total DESC
LIMIT 10;

-- Sellers with high shipping charges
SELECT
    seller_id,
    COUNT(*) AS total_items_sold,
    ROUND(AVG(shipping_charges), 2) AS avg_shipping_charge,
    ROUND(SUM(shipping_charges), 2) AS total_shipping_charges
FROM order_items
GROUP BY seller_id
HAVING COUNT(*) >= 3
ORDER BY avg_shipping_charge DESC
LIMIT 10;

-- Number of unique products and sellers
SELECT
    COUNT(DISTINCT product_id) AS unique_products,
    COUNT(DISTINCT seller_id) AS unique_sellers,
    COUNT(DISTINCT order_id) AS unique_orders
FROM order_items;

-- Seller performance summary
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS orders_fulfilled,
    COUNT(DISTINCT product_id) AS unique_products_sold,
    COUNT(*) AS total_items_sold,
    ROUND(AVG(price), 2) AS avg_item_price,
    ROUND(SUM(price + shipping_charges), 2) AS total_revenue
FROM order_items
GROUP BY seller_id
ORDER BY total_revenue DESC;