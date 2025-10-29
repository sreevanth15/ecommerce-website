#!/bin/bash

# E-Commerce Database Setup Script
# This script sets up the complete e-commerce database

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}E-Commerce Database Setup${NC}"
echo -e "${GREEN}================================${NC}"
echo

# Prompt for MySQL credentials
read -p "Enter MySQL username [root]: " DB_USER
DB_USER=${DB_USER:-root}

read -sp "Enter MySQL password: " DB_PASS
echo

read -p "Enter database name [ecommerce_db]: " DB_NAME
DB_NAME=${DB_NAME:-ecommerce_db}

echo
echo -e "${YELLOW}Setting up database: $DB_NAME${NC}"
echo

# Create database
echo -e "${YELLOW}Step 1: Creating database...${NC}"
mysql -u "$DB_USER" -p"$DB_PASS" -e "CREATE DATABASE IF NOT EXISTS $DB_NAME CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>/dev/null

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Database created successfully${NC}"
else
    echo -e "${RED}✗ Failed to create database${NC}"
    exit 1
fi

# Create schema
echo
echo -e "${YELLOW}Step 2: Creating tables and schema...${NC}"
mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" < schema.sql 2>/dev/null

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Schema created successfully${NC}"
else
    echo -e "${RED}✗ Failed to create schema${NC}"
    exit 1
fi

# Insert sample data
echo
echo -e "${YELLOW}Step 3: Inserting sample data...${NC}"
mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" < insert_data.sql 2>/dev/null

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Sample data inserted successfully${NC}"
else
    echo -e "${RED}✗ Failed to insert sample data${NC}"
    exit 1
fi

# Create views
echo
echo -e "${YELLOW}Step 4: Creating database views...${NC}"
mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" < views.sql 2>/dev/null

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Views created successfully${NC}"
else
    echo -e "${RED}✗ Failed to create views${NC}"
    exit 1
fi

# Display statistics
echo
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}Setup Complete!${NC}"
echo -e "${GREEN}================================${NC}"
echo

echo -e "${YELLOW}Database Statistics:${NC}"
echo "-------------------"

# Count tables
TABLE_COUNT=$(mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -sN -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '$DB_NAME' AND table_type = 'BASE TABLE';")
echo -e "Tables: ${GREEN}$TABLE_COUNT${NC}"

# Count views
VIEW_COUNT=$(mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -sN -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '$DB_NAME' AND table_type = 'VIEW';")
echo -e "Views: ${GREEN}$VIEW_COUNT${NC}"

# Count customers
CUSTOMER_COUNT=$(mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -sN -e "SELECT COUNT(*) FROM customers;")
echo -e "Sample Customers: ${GREEN}$CUSTOMER_COUNT${NC}"

# Count products
PRODUCT_COUNT=$(mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -sN -e "SELECT COUNT(*) FROM products;")
echo -e "Sample Products: ${GREEN}$PRODUCT_COUNT${NC}"

# Count orders
ORDER_COUNT=$(mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -sN -e "SELECT COUNT(*) FROM orders;")
echo -e "Sample Orders: ${GREEN}$ORDER_COUNT${NC}"

echo
echo -e "${YELLOW}To connect to your database:${NC}"
echo "mysql -u $DB_USER -p $DB_NAME"
echo
echo -e "${YELLOW}To view sample queries:${NC}"
echo "cat queries.sql"
echo
echo -e "${GREEN}Happy querying!${NC}"
