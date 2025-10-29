-- Sample Data for E-Commerce Database

-- =====================================================
-- INSERT PAYMENT METHODS
-- =====================================================
INSERT INTO payment_methods (method_name, description, is_active) VALUES
('Credit Card', 'Visa, MasterCard, American Express', TRUE),
('Debit Card', 'Bank debit cards', TRUE),
('PayPal', 'PayPal payment gateway', TRUE),
('Apple Pay', 'Apple Pay mobile payment', TRUE),
('Google Pay', 'Google Pay mobile payment', TRUE),
('Bank Transfer', 'Direct bank transfer', TRUE),
('Cash on Delivery', 'Pay when receiving the order', TRUE);

-- =====================================================
-- INSERT SHIPPING METHODS
-- =====================================================
INSERT INTO shipping_methods (method_name, description, base_cost, estimated_days, is_active) VALUES
('Standard Shipping', 'Regular ground shipping', 5.99, 7, TRUE),
('Express Shipping', 'Faster delivery', 15.99, 3, TRUE),
('Overnight Shipping', 'Next day delivery', 29.99, 1, TRUE),
('Free Shipping', 'Free standard shipping for orders over $50', 0.00, 7, TRUE),
('International Shipping', 'International delivery', 39.99, 14, TRUE);

-- =====================================================
-- INSERT CUSTOMERS
-- =====================================================
INSERT INTO customers (email, password_hash, first_name, last_name, phone, date_of_birth, is_active) VALUES
('john.doe@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'John', 'Doe', '+1-555-0101', '1990-05-15', TRUE),
('jane.smith@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Jane', 'Smith', '+1-555-0102', '1988-08-22', TRUE),
('mike.johnson@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Mike', 'Johnson', '+1-555-0103', '1995-03-10', TRUE),
('sarah.williams@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Sarah', 'Williams', '+1-555-0104', '1992-11-30', TRUE),
('david.brown@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'David', 'Brown', '+1-555-0105', '1985-07-18', TRUE),
('emily.davis@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Emily', 'Davis', '+1-555-0106', '1993-12-05', TRUE),
('robert.miller@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Robert', 'Miller', '+1-555-0107', '1987-09-25', TRUE),
('lisa.wilson@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Lisa', 'Wilson', '+1-555-0108', '1991-04-14', TRUE);

-- =====================================================
-- INSERT ADDRESSES
-- =====================================================
INSERT INTO addresses (customer_id, address_type, is_default, street_address, apartment, city, state, postal_code, country) VALUES
(1, 'both', TRUE, '123 Main Street', 'Apt 4B', 'New York', 'NY', '10001', 'USA'),
(1, 'shipping', FALSE, '456 Oak Avenue', NULL, 'Brooklyn', 'NY', '11201', 'USA'),
(2, 'both', TRUE, '789 Pine Road', 'Suite 200', 'Los Angeles', 'CA', '90001', 'USA'),
(3, 'both', TRUE, '321 Elm Street', NULL, 'Chicago', 'IL', '60601', 'USA'),
(4, 'both', TRUE, '654 Maple Drive', 'Unit 5', 'Houston', 'TX', '77001', 'USA'),
(5, 'both', TRUE, '987 Cedar Lane', NULL, 'Phoenix', 'AZ', '85001', 'USA'),
(6, 'both', TRUE, '147 Birch Boulevard', 'Apt 12', 'Philadelphia', 'PA', '19019', 'USA'),
(7, 'both', TRUE, '258 Spruce Court', NULL, 'San Antonio', 'TX', '78201', 'USA'),
(8, 'both', TRUE, '369 Walnut Way', 'Floor 3', 'San Diego', 'CA', '92101', 'USA');

-- =====================================================
-- INSERT CATEGORIES
-- =====================================================
INSERT INTO categories (category_name, parent_category_id, description, slug, is_active) VALUES
('Electronics', NULL, 'Electronic devices and accessories', 'electronics', TRUE),
('Clothing', NULL, 'Apparel and fashion items', 'clothing', TRUE),
('Home & Garden', NULL, 'Home improvement and garden supplies', 'home-garden', TRUE),
('Sports & Outdoors', NULL, 'Sports equipment and outdoor gear', 'sports-outdoors', TRUE),
('Books', NULL, 'Books and reading materials', 'books', TRUE),
('Toys & Games', NULL, 'Toys and gaming products', 'toys-games', TRUE);

-- Subcategories
INSERT INTO categories (category_name, parent_category_id, description, slug, is_active) VALUES
('Smartphones', 1, 'Mobile phones and accessories', 'smartphones', TRUE),
('Laptops', 1, 'Laptop computers', 'laptops', TRUE),
('Headphones', 1, 'Audio headphones and earbuds', 'headphones', TRUE),
('Men''s Clothing', 2, 'Clothing for men', 'mens-clothing', TRUE),
('Women''s Clothing', 2, 'Clothing for women', 'womens-clothing', TRUE),
('Furniture', 3, 'Home furniture', 'furniture', TRUE),
('Fitness Equipment', 4, 'Exercise and fitness gear', 'fitness-equipment', TRUE),
('Fiction', 5, 'Fiction books', 'fiction', TRUE),
('Board Games', 6, 'Board games for all ages', 'board-games', TRUE);

-- =====================================================
-- INSERT PRODUCTS
-- =====================================================
INSERT INTO products (product_name, category_id, sku, description, price, cost_price, stock_quantity, reorder_level, weight, brand, is_active, featured) VALUES
-- Electronics
('iPhone 15 Pro', 7, 'ELEC-IPH15P-001', 'Latest Apple iPhone with A17 Pro chip, 256GB storage', 999.99, 750.00, 50, 10, 0.21, 'Apple', TRUE, TRUE),
('Samsung Galaxy S24', 7, 'ELEC-SAMS24-001', 'Samsung flagship smartphone with 512GB storage', 899.99, 680.00, 45, 10, 0.19, 'Samsung', TRUE, TRUE),
('MacBook Pro 16"', 8, 'ELEC-MBP16-001', 'Apple MacBook Pro with M3 chip, 32GB RAM, 1TB SSD', 2499.99, 1900.00, 30, 5, 2.15, 'Apple', TRUE, TRUE),
('Dell XPS 15', 8, 'ELEC-DELLXPS-001', 'Dell premium laptop, Intel i9, 32GB RAM, 1TB SSD', 1899.99, 1400.00, 25, 5, 2.05, 'Dell', TRUE, FALSE),
('Sony WH-1000XM5', 9, 'ELEC-SONYWH-001', 'Premium noise-cancelling wireless headphones', 399.99, 280.00, 100, 20, 0.25, 'Sony', TRUE, TRUE),
('AirPods Pro 2', 9, 'ELEC-AIRPOD-001', 'Apple wireless earbuds with active noise cancellation', 249.99, 180.00, 120, 25, 0.05, 'Apple', TRUE, FALSE),
('iPad Air', 1, 'ELEC-IPADAIR-001', 'Apple iPad Air with M1 chip, 256GB', 749.99, 550.00, 60, 15, 0.46, 'Apple', TRUE, FALSE),
('Samsung 4K Smart TV 55"', 1, 'ELEC-SAM55TV-001', '55-inch 4K UHD Smart TV with HDR', 699.99, 500.00, 20, 5, 15.50, 'Samsung', TRUE, FALSE),

-- Clothing
('Men''s Leather Jacket', 10, 'CLO-MLJACK-001', 'Genuine leather jacket for men, black', 199.99, 120.00, 40, 10, 1.20, 'LeatherCraft', TRUE, FALSE),
('Women''s Summer Dress', 11, 'CLO-WSDRESS-001', 'Floral print summer dress, cotton blend', 79.99, 40.00, 75, 15, 0.35, 'SummerStyle', TRUE, FALSE),
('Men''s Denim Jeans', 10, 'CLO-MJEANS-001', 'Classic fit denim jeans, dark blue', 59.99, 30.00, 100, 20, 0.60, 'DenimCo', TRUE, FALSE),
('Women''s Yoga Pants', 11, 'CLO-WYOGA-001', 'Comfortable yoga pants, moisture-wicking', 49.99, 25.00, 150, 30, 0.25, 'ActiveWear', TRUE, TRUE),

-- Home & Garden
('Modern Sofa 3-Seater', 12, 'HOME-SOFA3-001', 'Contemporary 3-seater sofa, gray fabric', 899.99, 600.00, 15, 3, 55.00, 'ComfortHome', TRUE, TRUE),
('Dining Table Set', 12, 'HOME-DINTAB-001', 'Wooden dining table with 6 chairs', 699.99, 450.00, 10, 2, 75.00, 'WoodCraft', TRUE, FALSE),
('Queen Size Bed Frame', 12, 'HOME-QBED-001', 'Modern queen size bed frame with storage', 549.99, 350.00, 20, 5, 65.00, 'SleepWell', TRUE, FALSE),

-- Sports & Outdoors
('Treadmill Pro', 13, 'SPORT-TREAD-001', 'Professional treadmill with touchscreen', 1299.99, 900.00, 12, 3, 85.00, 'FitnessPro', TRUE, TRUE),
('Yoga Mat Premium', 13, 'SPORT-YMAT-001', 'Extra thick yoga mat with carry strap', 39.99, 18.00, 200, 40, 1.20, 'YogaLife', TRUE, FALSE),
('Dumbbells Set 50lb', 13, 'SPORT-DUMB50-001', 'Adjustable dumbbells set up to 50 pounds', 299.99, 180.00, 35, 8, 25.00, 'PowerLift', TRUE, FALSE),
('Camping Tent 4-Person', 4, 'SPORT-TENT4-001', 'Waterproof camping tent for 4 people', 199.99, 120.00, 25, 5, 8.50, 'OutdoorAdv', TRUE, FALSE),

-- Books
('The Great Novel', 14, 'BOOK-GREAT-001', 'Bestselling fiction novel', 24.99, 12.00, 300, 50, 0.65, 'Penguin Books', TRUE, FALSE),
('Cookbook Deluxe', 5, 'BOOK-COOK-001', 'Complete cookbook with 500 recipes', 34.99, 18.00, 150, 30, 1.20, 'Food Press', TRUE, FALSE),
('Learn Programming', 5, 'BOOK-PROG-001', 'Complete guide to modern programming', 49.99, 25.00, 100, 20, 0.95, 'Tech Books', TRUE, TRUE),

-- Toys & Games
('Strategy Board Game', 15, 'TOY-STRAT-001', 'Award-winning strategy board game', 59.99, 30.00, 80, 15, 2.30, 'GameMaster', TRUE, FALSE),
('LEGO Architecture Set', 6, 'TOY-LEGO-001', 'Empire State Building LEGO set', 129.99, 75.00, 50, 10, 1.80, 'LEGO', TRUE, TRUE),
('RC Drone with Camera', 6, 'TOY-DRONE-001', '4K camera drone with GPS', 399.99, 250.00, 30, 8, 0.95, 'SkyFly', TRUE, TRUE);

-- =====================================================
-- INSERT PRODUCT IMAGES
-- =====================================================
INSERT INTO product_images (product_id, image_url, alt_text, is_primary, display_order) VALUES
(1, '/images/products/iphone15pro-front.jpg', 'iPhone 15 Pro front view', TRUE, 1),
(1, '/images/products/iphone15pro-back.jpg', 'iPhone 15 Pro back view', FALSE, 2),
(2, '/images/products/samsung-s24-front.jpg', 'Samsung Galaxy S24', TRUE, 1),
(3, '/images/products/macbook-pro-16.jpg', 'MacBook Pro 16 inch', TRUE, 1),
(4, '/images/products/dell-xps-15.jpg', 'Dell XPS 15', TRUE, 1),
(5, '/images/products/sony-wh1000xm5.jpg', 'Sony WH-1000XM5 Headphones', TRUE, 1),
(6, '/images/products/airpods-pro-2.jpg', 'AirPods Pro 2', TRUE, 1),
(9, '/images/products/leather-jacket.jpg', 'Men''s Leather Jacket', TRUE, 1),
(10, '/images/products/summer-dress.jpg', 'Women''s Summer Dress', TRUE, 1),
(13, '/images/products/modern-sofa.jpg', 'Modern 3-Seater Sofa', TRUE, 1),
(16, '/images/products/treadmill-pro.jpg', 'Professional Treadmill', TRUE, 1);

-- =====================================================
-- INSERT CARTS
-- =====================================================
INSERT INTO carts (customer_id, session_id, expires_at) VALUES
(1, 'sess_1234567890', DATE_ADD(NOW(), INTERVAL 7 DAY)),
(2, 'sess_2345678901', DATE_ADD(NOW(), INTERVAL 7 DAY)),
(3, 'sess_3456789012', DATE_ADD(NOW(), INTERVAL 7 DAY));

-- =====================================================
-- INSERT CART ITEMS
-- =====================================================
INSERT INTO cart_items (cart_id, product_id, quantity) VALUES
(1, 1, 1),  -- Customer 1: iPhone 15 Pro
(1, 5, 1),  -- Customer 1: Sony Headphones
(2, 3, 1),  -- Customer 2: MacBook Pro
(2, 6, 2),  -- Customer 2: 2x AirPods Pro
(3, 16, 1), -- Customer 3: Treadmill
(3, 17, 1); -- Customer 3: Yoga Mat

-- =====================================================
-- INSERT ORDERS
-- =====================================================
INSERT INTO orders (
    order_number, customer_id, order_status, shipping_address_id, billing_address_id,
    payment_method_id, payment_status, shipping_method_id, shipping_cost,
    subtotal, tax_amount, discount_amount, total_amount, order_date
) VALUES
('ORD-2024-0001', 1, 'delivered', 1, 1, 1, 'completed', 1, 5.99, 1399.98, 112.00, 50.00, 1467.97, '2024-10-01 10:30:00'),
('ORD-2024-0002', 2, 'shipped', 3, 3, 3, 'completed', 2, 15.99, 749.99, 60.00, 0.00, 825.98, '2024-10-05 14:20:00'),
('ORD-2024-0003', 3, 'processing', 4, 4, 1, 'completed', 1, 5.99, 299.99, 24.00, 0.00, 329.98, '2024-10-10 09:15:00'),
('ORD-2024-0004', 4, 'delivered', 5, 5, 2, 'completed', 4, 0.00, 899.99, 72.00, 0.00, 971.99, '2024-10-12 16:45:00'),
('ORD-2024-0005', 5, 'delivered', 6, 6, 1, 'completed', 1, 5.99, 549.99, 44.00, 25.00, 574.98, '2024-10-15 11:30:00'),
('ORD-2024-0006', 1, 'delivered', 1, 1, 1, 'completed', 2, 15.99, 2499.99, 200.00, 100.00, 2615.98, '2024-10-18 13:20:00'),
('ORD-2024-0007', 6, 'pending', 7, 7, 4, 'pending', 1, 5.99, 199.99, 16.00, 0.00, 221.98, '2024-10-25 10:00:00'),
('ORD-2024-0008', 7, 'processing', 8, 8, 1, 'completed', 3, 29.99, 1299.99, 104.00, 0.00, 1433.98, '2024-10-26 15:30:00');

-- =====================================================
-- INSERT ORDER ITEMS
-- =====================================================
INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount, total_price) VALUES
-- Order 1
(1, 1, 1, 999.99, 50.00, 949.99),
(1, 5, 1, 399.99, 0.00, 399.99),

-- Order 2
(2, 7, 1, 749.99, 0.00, 749.99),

-- Order 3
(3, 16, 1, 299.99, 0.00, 299.99),

-- Order 4
(4, 13, 1, 899.99, 0.00, 899.99),

-- Order 5
(5, 15, 1, 549.99, 25.00, 524.99),

-- Order 6
(6, 3, 1, 2499.99, 100.00, 2399.99),

-- Order 7
(7, 9, 1, 199.99, 0.00, 199.99),

-- Order 8
(8, 16, 1, 1299.99, 0.00, 1299.99);

-- =====================================================
-- INSERT REVIEWS
-- =====================================================
INSERT INTO reviews (product_id, customer_id, order_id, rating, title, review_text, is_verified_purchase, is_approved, helpful_count) VALUES
(1, 1, 1, 5, 'Amazing Phone!', 'The iPhone 15 Pro exceeded my expectations. Camera quality is outstanding and the A17 chip is blazing fast.', TRUE, TRUE, 15),
(5, 1, 1, 5, 'Best Headphones Ever', 'The noise cancellation is incredible. Perfect for traveling and working from home.', TRUE, TRUE, 23),
(7, 2, 2, 4, 'Great iPad', 'Very responsive and great for work. Battery life could be better.', TRUE, TRUE, 8),
(13, 4, 4, 5, 'Comfortable and Stylish', 'This sofa is perfect for my living room. Very comfortable and looks amazing.', TRUE, TRUE, 12),
(15, 5, 5, 4, 'Solid Bed Frame', 'Good quality bed frame with lots of storage. Assembly took a while but worth it.', TRUE, TRUE, 6),
(3, 1, 6, 5, 'Perfect for Work', 'Best laptop I have ever owned. Performance is incredible for video editing and coding.', TRUE, TRUE, 18),
(16, 3, 3, 4, 'Great Treadmill', 'Solid build quality. The touchscreen is very responsive. A bit noisy at high speeds.', TRUE, TRUE, 9),
(1, 3, NULL, 5, 'Highly Recommended', 'Switched from Android and very happy with this decision. iOS ecosystem is seamless.', FALSE, TRUE, 5),
(3, 5, NULL, 5, 'Worth Every Penny', 'The M3 chip is a beast. Handles everything I throw at it with ease.', FALSE, TRUE, 11);

-- Update shipped and delivered dates for completed orders
UPDATE orders SET shipped_date = DATE_ADD(order_date, INTERVAL 1 DAY) WHERE order_status IN ('shipped', 'delivered');
UPDATE orders SET delivered_date = DATE_ADD(order_date, INTERVAL 5 DAY) WHERE order_status = 'delivered';
UPDATE orders SET payment_date = order_date WHERE payment_status = 'completed';
