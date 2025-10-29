# E-Commerce Database - Data Modeling Project

A comprehensive SQL database design for a full-featured e-commerce platform with customer management, product catalog, order processing, reviews, and analytics.

## 📋 Table of Contents
- [Overview](#overview)
- [Database Schema](#database-schema)
- [Entity Relationship Diagram](#entity-relationship-diagram)
- [Tables Description](#tables-description)
- [Setup Instructions](#setup-instructions)
- [Sample Queries](#sample-queries)
- [Views](#views)
- [Features](#features)
- [Business Use Cases](#business-use-cases)

## 🎯 Overview

This project implements a complete e-commerce database system with the following capabilities:
- Customer registration and profile management
- Multi-level product categorization
- Shopping cart functionality
- Order processing and tracking
- Payment and shipping management
- Product reviews and ratings
- Inventory management
- Analytics and reporting

## 📊 Database Schema

### Core Tables
1. **customers** - Customer accounts and profiles
2. **addresses** - Customer shipping and billing addresses
3. **categories** - Hierarchical product categories
4. **products** - Product catalog with pricing and inventory
5. **product_images** - Product image gallery
6. **carts** - Shopping cart management
7. **cart_items** - Items in shopping carts
8. **orders** - Customer orders
9. **order_items** - Line items in orders
10. **reviews** - Product reviews and ratings
11. **payment_methods** - Available payment options
12. **shipping_methods** - Shipping options and costs

## 🔗 Entity Relationship Diagram

```
┌─────────────┐         ┌─────────────┐         ┌─────────────┐
│  customers  │────────<│  addresses  │         │ categories  │
└─────────────┘         └─────────────┘         └─────────────┘
       │                                                │
       │                                                │
       ├────────────┐                                   │
       │            │                                   │
       ▼            ▼                            ┌──────▼──────┐
┌─────────┐   ┌─────────┐                       │  products   │
│  carts  │   │ orders  │                       └──────┬──────┘
└────┬────┘   └────┬────┘                              │
     │             │                                    │
     │             ├──────────┐                         │
     ▼             ▼          ▼                         │
┌───────────┐ ┌──────────┐ ┌──────┐            ┌──────▼──────────┐
│cart_items │ │order_items│ │reviews│◄──────────┤ product_images  │
└───────────┘ └──────────┘ └──────┘            └─────────────────┘
```

## 📚 Tables Description

### Customers Table
Stores customer account information including authentication, contact details, and account status.

**Key Fields:**
- `customer_id` (PK) - Unique customer identifier
- `email` - Customer email (unique)
- `password_hash` - Encrypted password
- `first_name`, `last_name` - Customer name
- `phone` - Contact number
- `date_of_birth` - Customer birthdate
- `created_at`, `updated_at` - Timestamps
- `is_active` - Account status

### Addresses Table
Manages multiple addresses per customer for shipping and billing.

**Key Fields:**
- `address_id` (PK)
- `customer_id` (FK) - Links to customers
- `address_type` - ENUM('shipping', 'billing', 'both')
- `is_default` - Default address flag
- Full address components (street, city, state, postal_code, country)

### Categories Table
Hierarchical product categorization with parent-child relationships.

**Key Fields:**
- `category_id` (PK)
- `category_name` - Category name
- `parent_category_id` (FK) - Self-referencing for hierarchy
- `slug` - URL-friendly identifier
- `is_active` - Active status

### Products Table
Complete product catalog with pricing, inventory, and ratings.

**Key Fields:**
- `product_id` (PK)
- `category_id` (FK) - Links to categories
- `sku` - Stock keeping unit (unique)
- `product_name`, `description`
- `price`, `cost_price` - Pricing information
- `stock_quantity`, `reorder_level` - Inventory management
- `rating`, `total_reviews` - Aggregated review data
- `featured`, `is_active` - Status flags

### Orders Table
Tracks customer orders through the entire lifecycle.

**Key Fields:**
- `order_id` (PK)
- `order_number` - Human-readable order identifier
- `customer_id` (FK)
- `order_status` - ENUM('pending', 'processing', 'shipped', 'delivered', 'cancelled', 'refunded')
- `payment_status` - ENUM('pending', 'completed', 'failed', 'refunded')
- Address and payment references
- Order totals (subtotal, tax, shipping, discount, total)
- Tracking and delivery information

### Order Items Table
Line items for each order with pricing snapshots.

**Key Fields:**
- `order_item_id` (PK)
- `order_id` (FK)
- `product_id` (FK)
- `quantity`, `unit_price`, `discount`, `total_price`

### Reviews Table
Customer product reviews with ratings and verification.

**Key Fields:**
- `review_id` (PK)
- `product_id` (FK), `customer_id` (FK), `order_id` (FK)
- `rating` - 1-5 stars
- `title`, `review_text`
- `is_verified_purchase`, `is_approved`
- `helpful_count` - Review helpfulness votes

## 🚀 Setup Instructions

### Prerequisites
- MySQL 8.0 or higher
- MySQL client or GUI tool (MySQL Workbench, phpMyAdmin, etc.)

### Installation Steps

1. **Create the Database**
```sql
CREATE DATABASE ecommerce_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ecommerce_db;
```

2. **Create Schema**
```bash
mysql -u username -p ecommerce_db < schema.sql
```

3. **Insert Sample Data**
```bash
mysql -u username -p ecommerce_db < insert_data.sql
```

4. **Create Views**
```bash
mysql -u username -p ecommerce_db < views.sql
```

### Alternative: All-in-One Setup
```bash
# Create database and run all scripts
mysql -u username -p << EOF
CREATE DATABASE IF NOT EXISTS ecommerce_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ecommerce_db;
source schema.sql;
source insert_data.sql;
source views.sql;
EOF
```

## 📝 Sample Queries

### Customer Analytics
```sql
-- Top 10 customers by spending
SELECT * FROM vw_top_customers LIMIT 10;

-- Customer lifetime value
SELECT * FROM vw_customer_summary ORDER BY lifetime_value DESC;
```

### Product Performance
```sql
-- Best selling products
SELECT * FROM vw_product_performance 
ORDER BY total_units_sold DESC 
LIMIT 10;

-- Products needing reorder
SELECT * FROM vw_low_stock_products;
```

### Sales Analytics
```sql
-- Monthly sales trends
SELECT * FROM vw_monthly_sales 
ORDER BY year DESC, month_number DESC;

-- Revenue by category
SELECT * FROM vw_sales_by_category;
```

### Inventory Management
```sql
-- Current inventory value
SELECT * FROM vw_inventory_summary;

-- Low stock alerts
SELECT * FROM vw_low_stock_products;
```

See `queries.sql` for 23+ comprehensive query examples.

## 👁️ Views

The database includes 20+ pre-built views for common operations:

### Product Views
- `vw_product_catalog` - Full product details
- `vw_product_performance` - Sales and profit metrics
- `vw_low_stock_products` - Inventory alerts

### Customer Views
- `vw_customer_summary` - Customer profiles with stats
- `vw_top_customers` - High-value customers
- `vw_inactive_customers` - Re-engagement opportunities

### Order Views
- `vw_order_details` - Complete order information
- `vw_recent_orders` - Recent order activity
- `vw_pending_orders` - Orders requiring attention

### Sales Views
- `vw_daily_sales` - Daily sales metrics
- `vw_monthly_sales` - Monthly trends
- `vw_sales_by_category` - Category performance

### Analytics Views
- `vw_dashboard_metrics` - Key business metrics
- `vw_abandoned_carts` - Recovery opportunities
- `vw_product_reviews` - Review analytics

## ✨ Features

### 1. Customer Management
- User registration and authentication
- Multiple addresses per customer
- Customer segmentation and analytics
- Inactive customer identification

### 2. Product Catalog
- Hierarchical categories
- Detailed product information
- Multiple product images
- SKU-based inventory tracking
- Featured products

### 3. Shopping Cart
- Persistent cart storage
- Guest and registered user carts
- Cart abandonment tracking

### 4. Order Processing
- Complete order lifecycle management
- Multiple payment methods
- Various shipping options
- Order status tracking
- Delivery tracking

### 5. Inventory Management
- Real-time stock tracking
- Automatic reorder alerts
- Inventory valuation
- Stock movement analysis

### 6. Reviews & Ratings
- Customer product reviews
- 5-star rating system
- Verified purchase badges
- Review approval workflow
- Automatic rating aggregation (via triggers)

### 7. Analytics & Reporting
- Customer lifetime value
- Product performance metrics
- Sales trends and forecasting
- Profit margin analysis
- Abandoned cart recovery

## 💼 Business Use Cases

### For Marketing
- Identify top customers for loyalty programs
- Find inactive customers for re-engagement campaigns
- Analyze abandoned carts for recovery emails
- Track product performance for promotions

### For Operations
- Monitor inventory levels and reorder points
- Track order fulfillment status
- Analyze shipping performance
- Manage product catalog

### For Finance
- Calculate revenue and profit margins
- Track payment method performance
- Generate sales reports
- Analyze discount effectiveness

### For Customer Service
- View complete customer order history
- Access customer contact information
- Track delivery status
- Manage product reviews

## 🔧 Database Triggers

### Automatic Rating Updates
Three triggers maintain product ratings automatically:
- `update_product_rating_after_insert` - New reviews
- `update_product_rating_after_update` - Review modifications
- `update_product_rating_after_delete` - Review deletions

## 📈 Performance Optimization

### Indexes
Strategic indexes on:
- Foreign keys
- Email addresses
- SKU codes
- Order numbers
- Order dates
- Product ratings
- Category slugs

### Constraints
- Primary keys on all tables
- Foreign key relationships
- Check constraints for data validity
- Unique constraints on business keys

## 🔒 Data Integrity

- Cascading deletes for dependent records
- Restrict on delete for critical references
- Default values for timestamps
- Enum types for status fields
- Not null constraints on required fields

## 📊 Sample Data

The database includes sample data for:
- 8 customers
- 25+ products across 6 categories
- 8 completed orders
- Multiple reviews and ratings
- Active shopping carts
- Various payment and shipping methods

## 🎓 Learning Objectives

This project demonstrates:
- Database normalization (3NF)
- Entity relationship modeling
- Hierarchical data structures
- Transaction management
- Aggregate functions and grouping
- Subqueries and joins
- Views and stored logic
- Triggers and automation
- Index optimization
- Data integrity constraints

## 📄 License

This project is provided as-is for educational and commercial use.

## 🤝 Contributing

Feel free to fork, modify, and expand this database design for your specific needs.

---

**Created with ❤️ for modern e-commerce applications**
