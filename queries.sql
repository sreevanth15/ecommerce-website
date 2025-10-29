-- Common E-Commerce SQL Queries
-- Analytics and Business Intelligence Queries

-- =====================================================
-- CUSTOMER QUERIES
-- =====================================================

-- 1. Get all customers with their total order count and total spent
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COALESCE(SUM(o.total_amount), 0) AS total_spent,
    MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
ORDER BY total_spent DESC;

-- 2. Find customers who haven't placed an order in the last 90 days
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    MAX(o.order_date) AS last_order_date,
    DATEDIFF(CURDATE(), MAX(o.order_date)) AS days_since_last_order
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
HAVING last_order_date IS NULL OR days_since_last_order > 90
ORDER BY days_since_last_order DESC;

-- 3. Top 10 customers by total spending
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spent,
    AVG(o.total_amount) AS avg_order_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.payment_status = 'completed'
GROUP BY c.customer_id, customer_name, c.email
ORDER BY total_spent DESC
LIMIT 10;

-- =====================================================
-- PRODUCT QUERIES
-- =====================================================

-- 4. Get all products with their category information and stock status
SELECT 
    p.product_id,
    p.product_name,
    p.sku,
    c.category_name,
    p.price,
    p.stock_quantity,
    CASE 
        WHEN p.stock_quantity = 0 THEN 'Out of Stock'
        WHEN p.stock_quantity <= p.reorder_level THEN 'Low Stock'
        ELSE 'In Stock'
    END AS stock_status,
    p.rating,
    p.total_reviews
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.is_active = TRUE
ORDER BY p.product_name;

-- 5. Top 10 best-selling products
SELECT 
    p.product_id,
    p.product_name,
    p.sku,
    c.category_name,
    COUNT(oi.order_item_id) AS times_ordered,
    SUM(oi.quantity) AS total_units_sold,
    SUM(oi.total_price) AS total_revenue,
    p.stock_quantity AS current_stock
FROM products p
JOIN categories c ON p.category_id = c.category_id
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('cancelled', 'refunded')
GROUP BY p.product_id, p.product_name, p.sku, c.category_name, p.stock_quantity
ORDER BY total_units_sold DESC
LIMIT 10;

-- 6. Products that need reordering (stock below reorder level)
SELECT 
    p.product_id,
    p.product_name,
    p.sku,
    c.category_name,
    p.stock_quantity,
    p.reorder_level,
    p.reorder_level - p.stock_quantity AS units_to_order,
    p.price
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.stock_quantity <= p.reorder_level AND p.is_active = TRUE
ORDER BY units_to_order DESC;

-- 7. Products with highest ratings and most reviews
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    p.rating,
    p.total_reviews,
    p.price
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.total_reviews >= 3 AND p.is_active = TRUE
ORDER BY p.rating DESC, p.total_reviews DESC
LIMIT 20;

-- =====================================================
-- ORDER QUERIES
-- =====================================================

-- 8. Get order details with customer and items information
SELECT 
    o.order_id,
    o.order_number,
    o.order_date,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    o.order_status,
    o.payment_status,
    COUNT(oi.order_item_id) AS total_items,
    o.subtotal,
    o.tax_amount,
    o.shipping_cost,
    o.discount_amount,
    o.total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.order_number, o.order_date, customer_name, c.email, 
         o.order_status, o.payment_status, o.subtotal, o.tax_amount, 
         o.shipping_cost, o.discount_amount, o.total_amount
ORDER BY o.order_date DESC;

-- 9. Orders pending processing
SELECT 
    o.order_id,
    o.order_number,
    o.order_date,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.phone,
    o.total_amount,
    o.payment_status,
    DATEDIFF(CURDATE(), o.order_date) AS days_pending
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status IN ('pending', 'processing')
ORDER BY o.order_date ASC;

-- 10. Monthly sales report
SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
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
GROUP BY month
ORDER BY month DESC;

-- =====================================================
-- REVENUE AND ANALYTICS QUERIES
-- =====================================================

-- 11. Revenue by category
SELECT 
    c.category_name,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.total_price) AS total_revenue,
    AVG(oi.unit_price) AS avg_product_price
FROM categories c
JOIN products p ON c.category_id = p.category_id
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.payment_status = 'completed'
GROUP BY c.category_name
ORDER BY total_revenue DESC;

-- 12. Calculate profit margins by product
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    p.price AS selling_price,
    p.cost_price,
    (p.price - p.cost_price) AS profit_per_unit,
    ROUND(((p.price - p.cost_price) / p.price) * 100, 2) AS profit_margin_percentage,
    COALESCE(SUM(oi.quantity), 0) AS units_sold,
    COALESCE(SUM(oi.total_price), 0) AS total_revenue,
    COALESCE(SUM(oi.quantity * p.cost_price), 0) AS total_cost,
    COALESCE(SUM(oi.total_price) - SUM(oi.quantity * p.cost_price), 0) AS total_profit
FROM products p
JOIN categories c ON p.category_id = c.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id AND o.payment_status = 'completed'
WHERE p.cost_price IS NOT NULL
GROUP BY p.product_id, p.product_name, c.category_name, p.price, p.cost_price
ORDER BY total_profit DESC;

-- 13. Customer Lifetime Value (CLV)
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.created_at AS customer_since,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS lifetime_value,
    AVG(o.total_amount) AS avg_order_value,
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS last_order_date,
    DATEDIFF(MAX(o.order_date), MIN(o.order_date)) AS customer_age_days
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.payment_status = 'completed'
GROUP BY c.customer_id, customer_name, c.email, c.created_at
HAVING total_orders > 0
ORDER BY lifetime_value DESC;

-- =====================================================
-- CART AND CONVERSION QUERIES
-- =====================================================

-- 14. Active shopping carts with items
SELECT 
    ca.cart_id,
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    COUNT(ci.cart_item_id) AS items_in_cart,
    SUM(p.price * ci.quantity) AS cart_value,
    ca.created_at,
    ca.updated_at,
    DATEDIFF(CURDATE(), ca.updated_at) AS days_inactive
FROM carts ca
LEFT JOIN customers c ON ca.customer_id = c.customer_id
JOIN cart_items ci ON ca.cart_id = ci.cart_id
JOIN products p ON ci.product_id = p.product_id
GROUP BY ca.cart_id, c.customer_id, customer_name, c.email, ca.created_at, ca.updated_at
HAVING items_in_cart > 0
ORDER BY cart_value DESC;

-- 15. Abandoned cart recovery opportunities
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
-- REVIEW AND RATING QUERIES
-- =====================================================

-- 16. Products with low ratings that need attention
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    p.rating,
    p.total_reviews,
    COUNT(r.review_id) AS negative_reviews
FROM products p
JOIN categories c ON p.category_id = c.category_id
LEFT JOIN reviews r ON p.product_id = r.product_id AND r.rating <= 2 AND r.is_approved = TRUE
WHERE p.total_reviews >= 3 AND p.rating < 3.5
GROUP BY p.product_id, p.product_name, c.category_name, p.rating, p.total_reviews
ORDER BY p.rating ASC, negative_reviews DESC;

-- 17. Recent reviews requiring approval
SELECT 
    r.review_id,
    p.product_name,
    CONCAT(c.first_name, ' ', c.last_name) AS reviewer_name,
    r.rating,
    r.title,
    r.review_text,
    r.is_verified_purchase,
    r.created_at
FROM reviews r
JOIN products p ON r.product_id = p.product_id
JOIN customers c ON r.customer_id = c.customer_id
WHERE r.is_approved = FALSE
ORDER BY r.created_at DESC;

-- =====================================================
-- INVENTORY QUERIES
-- =====================================================

-- 18. Inventory value by category
SELECT 
    c.category_name,
    COUNT(p.product_id) AS product_count,
    SUM(p.stock_quantity) AS total_units,
    SUM(p.stock_quantity * p.cost_price) AS inventory_cost_value,
    SUM(p.stock_quantity * p.price) AS inventory_retail_value,
    SUM(p.stock_quantity * (p.price - p.cost_price)) AS potential_profit
FROM categories c
JOIN products p ON c.category_id = p.category_id
WHERE p.is_active = TRUE AND p.cost_price IS NOT NULL
GROUP BY c.category_name
ORDER BY inventory_retail_value DESC;

-- 19. Fast-moving vs slow-moving products
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    p.stock_quantity,
    COALESCE(SUM(oi.quantity), 0) AS units_sold_30_days,
    CASE 
        WHEN COALESCE(SUM(oi.quantity), 0) > 20 THEN 'Fast Moving'
        WHEN COALESCE(SUM(oi.quantity), 0) BETWEEN 5 AND 20 THEN 'Medium Moving'
        WHEN COALESCE(SUM(oi.quantity), 0) > 0 THEN 'Slow Moving'
        ELSE 'No Sales'
    END AS movement_category,
    p.price
FROM products p
JOIN categories c ON p.category_id = c.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id 
    AND o.order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
    AND o.payment_status = 'completed'
WHERE p.is_active = TRUE
GROUP BY p.product_id, p.product_name, c.category_name, p.stock_quantity, p.price
ORDER BY units_sold_30_days DESC;

-- =====================================================
-- SHIPPING AND FULFILLMENT QUERIES
-- =====================================================

-- 20. Orders ready to ship
SELECT 
    o.order_id,
    o.order_number,
    o.order_date,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    CONCAT(a.street_address, ', ', a.city, ', ', a.state, ' ', a.postal_code) AS shipping_address,
    sm.method_name AS shipping_method,
    o.total_amount,
    COUNT(oi.order_item_id) AS total_items
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN addresses a ON o.shipping_address_id = a.address_id
LEFT JOIN shipping_methods sm ON o.shipping_method_id = sm.shipping_method_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'processing' AND o.payment_status = 'completed'
GROUP BY o.order_id, o.order_number, o.order_date, customer_name, 
         shipping_address, sm.method_name, o.total_amount
ORDER BY o.order_date ASC;

-- 21. Shipping performance metrics
SELECT 
    sm.method_name,
    COUNT(o.order_id) AS total_shipments,
    AVG(DATEDIFF(o.delivered_date, o.shipped_date)) AS avg_delivery_days,
    AVG(o.shipping_cost) AS avg_shipping_cost,
    SUM(o.shipping_cost) AS total_shipping_revenue
FROM orders o
JOIN shipping_methods sm ON o.shipping_method_id = sm.shipping_method_id
WHERE o.order_status = 'delivered' AND o.shipped_date IS NOT NULL AND o.delivered_date IS NOT NULL
GROUP BY sm.method_name
ORDER BY total_shipments DESC;

-- =====================================================
-- SEARCH AND FILTER QUERIES
-- =====================================================

-- 22. Search products by keyword (example: 'phone')
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.rating,
    p.total_reviews,
    p.stock_quantity,
    CASE 
        WHEN p.stock_quantity = 0 THEN 'Out of Stock'
        ELSE 'In Stock'
    END AS availability
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE (p.product_name LIKE '%phone%' OR p.description LIKE '%phone%')
  AND p.is_active = TRUE
ORDER BY p.rating DESC, p.total_reviews DESC;

-- 23. Products within price range
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.rating,
    p.stock_quantity
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.price BETWEEN 100 AND 500
  AND p.is_active = TRUE
  AND p.stock_quantity > 0
ORDER BY p.price ASC;
