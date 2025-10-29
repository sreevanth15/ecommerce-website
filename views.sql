-- Database Views for E-Commerce Analytics
-- These views simplify complex queries and provide quick access to business metrics

-- =====================================================
-- PRODUCT VIEWS
-- =====================================================

-- View: Product Catalog with full details
CREATE OR REPLACE VIEW vw_product_catalog AS
SELECT 
    p.product_id,
    p.product_name,
    p.sku,
    c.category_name,
    pc.category_name AS parent_category,
    p.description,
    p.price,
    p.stock_quantity,
    CASE 
        WHEN p.stock_quantity = 0 THEN 'Out of Stock'
        WHEN p.stock_quantity <= p.reorder_level THEN 'Low Stock'
        ELSE 'In Stock'
    END AS stock_status,
    p.rating,
    p.total_reviews,
    p.brand,
    p.weight,
    p.featured,
    p.is_active,
    p.created_at
FROM products p
JOIN categories c ON p.category_id = c.category_id
LEFT JOIN categories pc ON c.parent_category_id = pc.category_id;

-- View: Product Performance Metrics
CREATE OR REPLACE VIEW vw_product_performance AS
SELECT 
    p.product_id,
    p.product_name,
    p.sku,
    c.category_name,
    p.price,
    p.cost_price,
    (p.price - p.cost_price) AS profit_per_unit,
    ROUND(((p.price - COALESCE(p.cost_price, 0)) / NULLIF(p.price, 0)) * 100, 2) AS profit_margin_percentage,
    COALESCE(SUM(oi.quantity), 0) AS total_units_sold,
    COALESCE(COUNT(DISTINCT oi.order_id), 0) AS times_ordered,
    COALESCE(SUM(oi.total_price), 0) AS total_revenue,
    COALESCE(SUM(oi.quantity * p.cost_price), 0) AS total_cost,
    COALESCE(SUM(oi.total_price) - SUM(oi.quantity * COALESCE(p.cost_price, 0)), 0) AS total_profit,
    p.rating,
    p.total_reviews,
    p.stock_quantity
FROM products p
JOIN categories c ON p.category_id = c.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id AND o.payment_status = 'completed'
GROUP BY p.product_id, p.product_name, p.sku, c.category_name, p.price, 
         p.cost_price, p.rating, p.total_reviews, p.stock_quantity;

-- View: Low Stock Products
CREATE OR REPLACE VIEW vw_low_stock_products AS
SELECT 
    p.product_id,
    p.product_name,
    p.sku,
    c.category_name,
    p.stock_quantity,
    p.reorder_level,
    (p.reorder_level - p.stock_quantity) AS units_needed,
    p.price,
    p.cost_price,
    (p.reorder_level - p.stock_quantity) * p.cost_price AS reorder_cost
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.stock_quantity <= p.reorder_level 
  AND p.is_active = TRUE
ORDER BY units_needed DESC;

-- =====================================================
-- CUSTOMER VIEWS
-- =====================================================

-- View: Customer Summary
CREATE OR REPLACE VIEW vw_customer_summary AS
SELECT 
    c.customer_id,
    c.email,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.phone,
    c.created_at AS customer_since,
    c.last_login,
    c.is_active,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COALESCE(SUM(CASE WHEN o.payment_status = 'completed' THEN o.total_amount ELSE 0 END), 0) AS lifetime_value,
    COALESCE(AVG(CASE WHEN o.payment_status = 'completed' THEN o.total_amount END), 0) AS avg_order_value,
    MAX(o.order_date) AS last_order_date,
    COUNT(DISTINCT r.review_id) AS total_reviews,
    COUNT(DISTINCT a.address_id) AS saved_addresses
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN reviews r ON c.customer_id = r.customer_id
LEFT JOIN addresses a ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.email, full_name, c.phone, c.created_at, c.last_login, c.is_active;

-- View: Top Customers
CREATE OR REPLACE VIEW vw_top_customers AS
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS lifetime_value,
    AVG(o.total_amount) AS avg_order_value,
    MAX(o.order_date) AS last_order_date,
    DATEDIFF(CURDATE(), MAX(o.order_date)) AS days_since_last_order
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.payment_status = 'completed'
GROUP BY c.customer_id, customer_name, c.email
HAVING total_orders >= 1
ORDER BY lifetime_value DESC;

-- View: Inactive Customers
CREATE OR REPLACE VIEW vw_inactive_customers AS
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    MAX(o.order_date) AS last_order_date,
    DATEDIFF(CURDATE(), MAX(o.order_date)) AS days_inactive,
    COUNT(o.order_id) AS previous_orders,
    SUM(o.total_amount) AS previous_lifetime_value
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, customer_name, c.email
HAVING last_order_date IS NOT NULL AND days_inactive > 90
ORDER BY days_inactive DESC;

-- =====================================================
-- ORDER VIEWS
-- =====================================================

-- View: Order Details
CREATE OR REPLACE VIEW vw_order_details AS
SELECT 
    o.order_id,
    o.order_number,
    o.order_date,
    o.order_status,
    o.payment_status,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.phone,
    CONCAT(sa.street_address, ', ', sa.city, ', ', sa.state, ' ', sa.postal_code) AS shipping_address,
    pm.method_name AS payment_method,
    sm.method_name AS shipping_method,
    o.subtotal,
    o.tax_amount,
    o.shipping_cost,
    o.discount_amount,
    o.total_amount,
    COUNT(oi.order_item_id) AS total_items,
    SUM(oi.quantity) AS total_units,
    o.tracking_number,
    o.shipped_date,
    o.delivered_date,
    DATEDIFF(o.delivered_date, o.order_date) AS delivery_time_days
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN addresses sa ON o.shipping_address_id = sa.address_id
LEFT JOIN payment_methods pm ON o.payment_method_id = pm.payment_method_id
LEFT JOIN shipping_methods sm ON o.shipping_method_id = sm.shipping_method_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.order_number, o.order_date, o.order_status, o.payment_status,
         customer_name, c.email, c.phone, shipping_address, pm.method_name, 
         sm.method_name, o.subtotal, o.tax_amount, o.shipping_cost, 
         o.discount_amount, o.total_amount, o.tracking_number, 
         o.shipped_date, o.delivered_date;

-- View: Recent Orders
CREATE OR REPLACE VIEW vw_recent_orders AS
SELECT 
    o.order_id,
    o.order_number,
    o.order_date,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    o.order_status,
    o.payment_status,
    o.total_amount,
    COUNT(oi.order_item_id) AS items_count
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY o.order_id, o.order_number, o.order_date, customer_name, 
         o.order_status, o.payment_status, o.total_amount
ORDER BY o.order_date DESC;

-- View: Pending Orders
CREATE OR REPLACE VIEW vw_pending_orders AS
SELECT 
    o.order_id,
    o.order_number,
    o.order_date,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.phone,
    o.order_status,
    o.payment_status,
    o.total_amount,
    DATEDIFF(CURDATE(), o.order_date) AS days_pending
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status IN ('pending', 'processing')
ORDER BY o.order_date ASC;

-- =====================================================
-- SALES AND REVENUE VIEWS
-- =====================================================

-- View: Daily Sales Summary
CREATE OR REPLACE VIEW vw_daily_sales AS
SELECT 
    DATE(o.order_date) AS sale_date,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    SUM(o.subtotal) AS gross_sales,
    SUM(o.tax_amount) AS total_tax,
    SUM(o.shipping_cost) AS total_shipping,
    SUM(o.discount_amount) AS total_discounts,
    SUM(o.total_amount) AS net_sales,
    AVG(o.total_amount) AS avg_order_value
FROM orders o
WHERE o.payment_status = 'completed'
GROUP BY sale_date
ORDER BY sale_date DESC;

-- View: Monthly Sales Summary
CREATE OR REPLACE VIEW vw_monthly_sales AS
SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    YEAR(o.order_date) AS year,
    MONTH(o.order_date) AS month_number,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    SUM(o.subtotal) AS gross_sales,
    SUM(o.tax_amount) AS total_tax,
    SUM(o.shipping_cost) AS total_shipping,
    SUM(o.discount_amount) AS total_discounts,
    SUM(o.total_amount) AS net_sales,
    AVG(o.total_amount) AS avg_order_value
FROM orders o
WHERE o.payment_status = 'completed'
GROUP BY month, year, month_number
ORDER BY year DESC, month_number DESC;

-- View: Sales by Category
CREATE OR REPLACE VIEW vw_sales_by_category AS
SELECT 
    c.category_id,
    c.category_name,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.total_price) AS total_revenue,
    AVG(oi.unit_price) AS avg_product_price,
    COUNT(DISTINCT p.product_id) AS products_in_category
FROM categories c
JOIN products p ON c.category_id = p.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id AND o.payment_status = 'completed'
GROUP BY c.category_id, c.category_name
ORDER BY total_revenue DESC;

-- View: Revenue by Payment Method
CREATE OR REPLACE VIEW vw_revenue_by_payment_method AS
SELECT 
    pm.method_name,
    COUNT(o.order_id) AS total_transactions,
    SUM(o.total_amount) AS total_revenue,
    AVG(o.total_amount) AS avg_transaction_value,
    COUNT(DISTINCT o.customer_id) AS unique_customers
FROM payment_methods pm
JOIN orders o ON pm.payment_method_id = o.payment_method_id
WHERE o.payment_status = 'completed'
GROUP BY pm.method_name
ORDER BY total_revenue DESC;

-- =====================================================
-- INVENTORY VIEWS
-- =====================================================

-- View: Inventory Summary
CREATE OR REPLACE VIEW vw_inventory_summary AS
SELECT 
    c.category_name,
    COUNT(p.product_id) AS product_count,
    SUM(p.stock_quantity) AS total_units,
    SUM(p.stock_quantity * COALESCE(p.cost_price, 0)) AS inventory_cost_value,
    SUM(p.stock_quantity * p.price) AS inventory_retail_value,
    SUM(p.stock_quantity * (p.price - COALESCE(p.cost_price, 0))) AS potential_profit,
    COUNT(CASE WHEN p.stock_quantity = 0 THEN 1 END) AS out_of_stock_count,
    COUNT(CASE WHEN p.stock_quantity <= p.reorder_level THEN 1 END) AS low_stock_count
FROM categories c
JOIN products p ON c.category_id = p.category_id
WHERE p.is_active = TRUE
GROUP BY c.category_name
ORDER BY inventory_retail_value DESC;

-- =====================================================
-- REVIEW VIEWS
-- =====================================================

-- View: Product Reviews Summary
CREATE OR REPLACE VIEW vw_product_reviews AS
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    COUNT(r.review_id) AS total_reviews,
    AVG(r.rating) AS average_rating,
    COUNT(CASE WHEN r.rating = 5 THEN 1 END) AS five_star_count,
    COUNT(CASE WHEN r.rating = 4 THEN 1 END) AS four_star_count,
    COUNT(CASE WHEN r.rating = 3 THEN 1 END) AS three_star_count,
    COUNT(CASE WHEN r.rating = 2 THEN 1 END) AS two_star_count,
    COUNT(CASE WHEN r.rating = 1 THEN 1 END) AS one_star_count,
    COUNT(CASE WHEN r.is_verified_purchase = TRUE THEN 1 END) AS verified_reviews
FROM products p
JOIN categories c ON p.category_id = c.category_id
LEFT JOIN reviews r ON p.product_id = r.product_id AND r.is_approved = TRUE
GROUP BY p.product_id, p.product_name, c.category_name
HAVING total_reviews > 0
ORDER BY average_rating DESC, total_reviews DESC;

-- =====================================================
-- SHOPPING CART VIEWS
-- =====================================================

-- View: Active Carts
CREATE OR REPLACE VIEW vw_active_carts AS
SELECT 
    ca.cart_id,
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    COUNT(ci.cart_item_id) AS items_count,
    SUM(p.price * ci.quantity) AS cart_value,
    ca.created_at,
    ca.updated_at,
    DATEDIFF(CURDATE(), ca.updated_at) AS days_inactive
FROM carts ca
LEFT JOIN customers c ON ca.customer_id = c.customer_id
JOIN cart_items ci ON ca.cart_id = ci.cart_id
JOIN products p ON ci.product_id = p.product_id
GROUP BY ca.cart_id, c.customer_id, customer_name, c.email, ca.created_at, ca.updated_at
ORDER BY cart_value DESC;

-- View: Abandoned Carts
CREATE OR REPLACE VIEW vw_abandoned_carts AS
SELECT 
    ca.cart_id,
    c.customer_id,
    c.email,
    c.first_name,
    COUNT(ci.cart_item_id) AS items_in_cart,
    SUM(p.price * ci.quantity) AS potential_revenue,
    ca.updated_at AS last_activity,
    DATEDIFF(CURDATE(), ca.updated_at) AS days_abandoned
FROM carts ca
JOIN customers c ON ca.customer_id = c.customer_id
JOIN cart_items ci ON ca.cart_id = ci.cart_id
JOIN products p ON ci.product_id = p.product_id
LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.order_date > ca.updated_at
WHERE o.order_id IS NULL
  AND DATEDIFF(CURDATE(), ca.updated_at) BETWEEN 1 AND 30
GROUP BY ca.cart_id, c.customer_id, c.email, c.first_name, ca.updated_at
ORDER BY potential_revenue DESC;

-- =====================================================
-- DASHBOARD METRICS VIEW
-- =====================================================

-- View: Business Dashboard Metrics
CREATE OR REPLACE VIEW vw_dashboard_metrics AS
SELECT 
    -- Today's metrics
    (SELECT COUNT(*) FROM orders WHERE DATE(order_date) = CURDATE()) AS orders_today,
    (SELECT COALESCE(SUM(total_amount), 0) FROM orders WHERE DATE(order_date) = CURDATE() AND payment_status = 'completed') AS revenue_today,
    
    -- This month's metrics
    (SELECT COUNT(*) FROM orders WHERE YEAR(order_date) = YEAR(CURDATE()) AND MONTH(order_date) = MONTH(CURDATE())) AS orders_this_month,
    (SELECT COALESCE(SUM(total_amount), 0) FROM orders WHERE YEAR(order_date) = YEAR(CURDATE()) AND MONTH(order_date) = MONTH(CURDATE()) AND payment_status = 'completed') AS revenue_this_month,
    
    -- Overall metrics
    (SELECT COUNT(*) FROM customers WHERE is_active = TRUE) AS total_active_customers,
    (SELECT COUNT(*) FROM products WHERE is_active = TRUE) AS total_active_products,
    (SELECT COUNT(*) FROM products WHERE stock_quantity <= reorder_level AND is_active = TRUE) AS products_low_stock,
    (SELECT COUNT(*) FROM orders WHERE order_status IN ('pending', 'processing')) AS pending_orders,
    
    -- Average values
    (SELECT AVG(total_amount) FROM orders WHERE payment_status = 'completed') AS avg_order_value,
    (SELECT AVG(rating) FROM products WHERE total_reviews > 0) AS avg_product_rating;
