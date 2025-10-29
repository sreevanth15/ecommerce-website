const express = require('express');
const router = express.Router();
const { promisePool } = require('../config/database');

// Create new order
router.post('/create', async (req, res) => {
    const connection = await promisePool.getConnection();
    
    try {
        await connection.beginTransaction();
        
        const {
            customerId,
            shippingAddressId,
            billingAddressId,
            paymentMethodId,
            shippingMethodId,
            items
        } = req.body;
        
        // Calculate totals
        let subtotal = 0;
        const orderItems = [];
        
        for (const item of items) {
            const [products] = await connection.query(
                'SELECT price, stock_quantity FROM products WHERE product_id = ?',
                [item.productId]
            );
            
            if (products.length === 0) {
                throw new Error(`Product ${item.productId} not found`);
            }
            
            const product = products[0];
            
            if (product.stock_quantity < item.quantity) {
                throw new Error(`Insufficient stock for product ${item.productId}`);
            }
            
            const itemTotal = product.price * item.quantity;
            subtotal += itemTotal;
            
            orderItems.push({
                productId: item.productId,
                quantity: item.quantity,
                unitPrice: product.price,
                totalPrice: itemTotal
            });
        }
        
        // Calculate other amounts
        const taxRate = 0.08; // 8% tax
        const taxAmount = parseFloat((subtotal * taxRate).toFixed(2));
        
        // Get shipping cost
        const [shippingMethods] = await connection.query(
            'SELECT base_cost FROM shipping_methods WHERE shipping_method_id = ?',
            [shippingMethodId]
        );
        const shippingCost = parseFloat(shippingMethods[0]?.base_cost || 0);
        
        const totalAmount = parseFloat((subtotal + taxAmount + shippingCost).toFixed(2));
        
        // Generate order number
        const orderNumber = `ORD-${Date.now()}-${customerId}`;
        
        // Create order
        const [orderResult] = await connection.query(
            `INSERT INTO orders (
                order_number, customer_id, order_status, shipping_address_id,
                billing_address_id, payment_method_id, payment_status,
                shipping_method_id, shipping_cost, subtotal, tax_amount,
                total_amount
            ) VALUES (?, ?, 'pending', ?, ?, ?, 'pending', ?, ?, ?, ?, ?)`,
            [
                orderNumber, customerId, shippingAddressId, billingAddressId,
                paymentMethodId, shippingMethodId, shippingCost, subtotal,
                taxAmount, totalAmount
            ]
        );
        
        const orderId = orderResult.insertId;
        
        // Insert order items and update stock
        for (const item of orderItems) {
            await connection.query(
                `INSERT INTO order_items (order_id, product_id, quantity, unit_price, total_price)
                 VALUES (?, ?, ?, ?, ?)`,
                [orderId, item.productId, item.quantity, item.unitPrice, item.totalPrice]
            );
            
            // Update product stock
            await connection.query(
                'UPDATE products SET stock_quantity = stock_quantity - ? WHERE product_id = ?',
                [item.quantity, item.productId]
            );
        }
        
        // Clear cart
        const [carts] = await connection.query(
            'SELECT cart_id FROM carts WHERE customer_id = ? ORDER BY created_at DESC LIMIT 1',
            [customerId]
        );
        
        if (carts.length > 0) {
            await connection.query('DELETE FROM cart_items WHERE cart_id = ?', [carts[0].cart_id]);
        }
        
        await connection.commit();
        
        res.status(201).json({
            message: 'Order created successfully',
            orderId,
            orderNumber,
            totalAmount
        });
        
    } catch (error) {
        await connection.rollback();
        console.error('Error creating order:', error);
        res.status(500).json({ error: error.message || 'Failed to create order' });
    } finally {
        connection.release();
    }
});

// Get order by ID
router.get('/:id', async (req, res) => {
    try {
        const { id } = req.params;
        
        const [orders] = await promisePool.query(`
            SELECT 
                o.*,
                CONCAT(c.first_name, ' ', c.last_name) as customer_name,
                c.email,
                pm.method_name as payment_method,
                sm.method_name as shipping_method
            FROM orders o
            JOIN customers c ON o.customer_id = c.customer_id
            LEFT JOIN payment_methods pm ON o.payment_method_id = pm.payment_method_id
            LEFT JOIN shipping_methods sm ON o.shipping_method_id = sm.shipping_method_id
            WHERE o.order_id = ?
        `, [id]);
        
        if (orders.length === 0) {
            return res.status(404).json({ error: 'Order not found' });
        }
        
        const order = orders[0];
        
        // Get order items
        const [items] = await promisePool.query(`
            SELECT 
                oi.*,
                p.product_name,
                (SELECT image_url FROM product_images WHERE product_id = p.product_id AND is_primary = TRUE LIMIT 1) as image_url
            FROM order_items oi
            JOIN products p ON oi.product_id = p.product_id
            WHERE oi.order_id = ?
        `, [id]);
        
        order.items = items;
        
        res.json(order);
    } catch (error) {
        console.error('Error fetching order:', error);
        res.status(500).json({ error: 'Failed to fetch order' });
    }
});

// Get customer orders
router.get('/customer/:customerId', async (req, res) => {
    try {
        const { customerId } = req.params;
        
        const [orders] = await promisePool.query(`
            SELECT 
                o.order_id,
                o.order_number,
                o.order_date,
                o.order_status,
                o.payment_status,
                o.total_amount,
                COUNT(oi.order_item_id) as item_count
            FROM orders o
            LEFT JOIN order_items oi ON o.order_id = oi.order_id
            WHERE o.customer_id = ?
            GROUP BY o.order_id
            ORDER BY o.order_date DESC
        `, [customerId]);
        
        res.json(orders);
    } catch (error) {
        console.error('Error fetching orders:', error);
        res.status(500).json({ error: 'Failed to fetch orders' });
    }
});

// Update order status
router.put('/:id/status', async (req, res) => {
    try {
        const { id } = req.params;
        const { orderStatus, paymentStatus } = req.body;
        
        const updates = [];
        const params = [];
        
        if (orderStatus) {
            updates.push('order_status = ?');
            params.push(orderStatus);
        }
        
        if (paymentStatus) {
            updates.push('payment_status = ?');
            params.push(paymentStatus);
            
            if (paymentStatus === 'completed') {
                updates.push('payment_date = NOW()');
            }
        }
        
        if (orderStatus === 'shipped') {
            updates.push('shipped_date = NOW()');
        }
        
        if (orderStatus === 'delivered') {
            updates.push('delivered_date = NOW()');
        }
        
        params.push(id);
        
        await promisePool.query(
            `UPDATE orders SET ${updates.join(', ')} WHERE order_id = ?`,
            params
        );
        
        res.json({ message: 'Order status updated' });
    } catch (error) {
        console.error('Error updating order:', error);
        res.status(500).json({ error: 'Failed to update order' });
    }
});

module.exports = router;
