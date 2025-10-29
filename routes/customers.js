const express = require('express');
const router = express.Router();
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const { promisePool } = require('../config/database');

// Register new customer
router.post('/register', async (req, res) => {
    try {
        const { email, password, firstName, lastName, phone, dateOfBirth } = req.body;
        
        // Check if email already exists
        const [existing] = await promisePool.query(
            'SELECT customer_id FROM customers WHERE email = ?',
            [email]
        );
        
        if (existing.length > 0) {
            return res.status(400).json({ error: 'Email already registered' });
        }
        
        // Hash password
        const passwordHash = await bcrypt.hash(password, 10);
        
        // Insert new customer
        const [result] = await promisePool.query(
            `INSERT INTO customers (email, password_hash, first_name, last_name, phone, date_of_birth)
             VALUES (?, ?, ?, ?, ?, ?)`,
            [email, passwordHash, firstName, lastName, phone, dateOfBirth]
        );
        
        // Generate JWT token
        const token = jwt.sign(
            { customerId: result.insertId, email },
            process.env.JWT_SECRET,
            { expiresIn: '7d' }
        );
        
        res.status(201).json({
            message: 'Registration successful',
            customerId: result.insertId,
            token
        });
    } catch (error) {
        console.error('Error registering customer:', error);
        res.status(500).json({ error: 'Registration failed' });
    }
});

// Login
router.post('/login', async (req, res) => {
    try {
        const { email, password } = req.body;
        
        const [customers] = await promisePool.query(
            'SELECT * FROM customers WHERE email = ? AND is_active = TRUE',
            [email]
        );
        
        if (customers.length === 0) {
            return res.status(401).json({ error: 'Invalid email or password' });
        }
        
        const customer = customers[0];
        
        // Verify password
        const isValid = await bcrypt.compare(password, customer.password_hash);
        
        if (!isValid) {
            return res.status(401).json({ error: 'Invalid email or password' });
        }
        
        // Update last login
        await promisePool.query(
            'UPDATE customers SET last_login = NOW() WHERE customer_id = ?',
            [customer.customer_id]
        );
        
        // Generate JWT token
        const token = jwt.sign(
            { customerId: customer.customer_id, email: customer.email },
            process.env.JWT_SECRET,
            { expiresIn: '7d' }
        );
        
        res.json({
            message: 'Login successful',
            customerId: customer.customer_id,
            firstName: customer.first_name,
            lastName: customer.last_name,
            email: customer.email,
            token
        });
    } catch (error) {
        console.error('Error logging in:', error);
        res.status(500).json({ error: 'Login failed' });
    }
});

// Get customer profile
router.get('/:id', async (req, res) => {
    try {
        const { id } = req.params;
        
        const [customers] = await promisePool.query(
            `SELECT customer_id, email, first_name, last_name, phone, date_of_birth, created_at
             FROM customers WHERE customer_id = ? AND is_active = TRUE`,
            [id]
        );
        
        if (customers.length === 0) {
            return res.status(404).json({ error: 'Customer not found' });
        }
        
        res.json(customers[0]);
    } catch (error) {
        console.error('Error fetching customer:', error);
        res.status(500).json({ error: 'Failed to fetch customer' });
    }
});

// Get customer orders
router.get('/:id/orders', async (req, res) => {
    try {
        const { id } = req.params;
        
        const [orders] = await promisePool.query(`
            SELECT 
                o.*,
                COUNT(oi.order_item_id) as item_count
            FROM orders o
            LEFT JOIN order_items oi ON o.order_id = oi.order_id
            WHERE o.customer_id = ?
            GROUP BY o.order_id
            ORDER BY o.order_date DESC
        `, [id]);
        
        res.json(orders);
    } catch (error) {
        console.error('Error fetching orders:', error);
        res.status(500).json({ error: 'Failed to fetch orders' });
    }
});

module.exports = router;
