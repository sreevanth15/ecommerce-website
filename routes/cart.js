const express = require('express');
const router = express.Router();
const { promisePool } = require('../config/database');

// Get cart by customer ID or session
router.get('/:customerId', async (req, res) => {
    try {
        const { customerId } = req.params;
        
        // Get or create cart
        let [carts] = await promisePool.query(
            'SELECT * FROM carts WHERE customer_id = ? ORDER BY created_at DESC LIMIT 1',
            [customerId]
        );
        
        let cartId;
        
        if (carts.length === 0) {
            // Create new cart
            const [result] = await promisePool.query(
                'INSERT INTO carts (customer_id, expires_at) VALUES (?, DATE_ADD(NOW(), INTERVAL 7 DAY))',
                [customerId]
            );
            cartId = result.insertId;
        } else {
            cartId = carts[0].cart_id;
        }
        
        // Get cart items with product details
        const [items] = await promisePool.query(`
            SELECT 
                ci.cart_item_id,
                ci.cart_id,
                ci.product_id,
                ci.quantity,
                p.product_name,
                p.price,
                p.stock_quantity,
                (p.price * ci.quantity) as subtotal,
                (SELECT image_url FROM product_images WHERE product_id = p.product_id AND is_primary = TRUE LIMIT 1) as image_url
            FROM cart_items ci
            JOIN products p ON ci.product_id = p.product_id
            WHERE ci.cart_id = ?
        `, [cartId]);
        
        const total = items.reduce((sum, item) => sum + parseFloat(item.subtotal), 0);
        
        res.json({
            cartId,
            items,
            total,
            itemCount: items.length
        });
    } catch (error) {
        console.error('Error fetching cart:', error);
        res.status(500).json({ error: 'Failed to fetch cart' });
    }
});

// Add item to cart
router.post('/add', async (req, res) => {
    try {
        const { customerId, productId, quantity = 1 } = req.body;
        
        // Get or create cart
        let [carts] = await promisePool.query(
            'SELECT cart_id FROM carts WHERE customer_id = ? ORDER BY created_at DESC LIMIT 1',
            [customerId]
        );
        
        let cartId;
        
        if (carts.length === 0) {
            const [result] = await promisePool.query(
                'INSERT INTO carts (customer_id, expires_at) VALUES (?, DATE_ADD(NOW(), INTERVAL 7 DAY))',
                [customerId]
            );
            cartId = result.insertId;
        } else {
            cartId = carts[0].cart_id;
        }
        
        // Check if item already in cart
        const [existing] = await promisePool.query(
            'SELECT * FROM cart_items WHERE cart_id = ? AND product_id = ?',
            [cartId, productId]
        );
        
        if (existing.length > 0) {
            // Update quantity
            await promisePool.query(
                'UPDATE cart_items SET quantity = quantity + ? WHERE cart_id = ? AND product_id = ?',
                [quantity, cartId, productId]
            );
        } else {
            // Add new item
            await promisePool.query(
                'INSERT INTO cart_items (cart_id, product_id, quantity) VALUES (?, ?, ?)',
                [cartId, productId, quantity]
            );
        }
        
        res.json({ message: 'Item added to cart', cartId });
    } catch (error) {
        console.error('Error adding to cart:', error);
        res.status(500).json({ error: 'Failed to add item to cart' });
    }
});

// Update cart item quantity
router.put('/update/:cartItemId', async (req, res) => {
    try {
        const { cartItemId } = req.params;
        const { quantity } = req.body;
        
        if (quantity <= 0) {
            // Remove item if quantity is 0 or less
            await promisePool.query('DELETE FROM cart_items WHERE cart_item_id = ?', [cartItemId]);
        } else {
            await promisePool.query(
                'UPDATE cart_items SET quantity = ? WHERE cart_item_id = ?',
                [quantity, cartItemId]
            );
        }
        
        res.json({ message: 'Cart updated' });
    } catch (error) {
        console.error('Error updating cart:', error);
        res.status(500).json({ error: 'Failed to update cart' });
    }
});

// Remove item from cart
router.delete('/remove/:cartItemId', async (req, res) => {
    try {
        const { cartItemId } = req.params;
        
        await promisePool.query('DELETE FROM cart_items WHERE cart_item_id = ?', [cartItemId]);
        
        res.json({ message: 'Item removed from cart' });
    } catch (error) {
        console.error('Error removing from cart:', error);
        res.status(500).json({ error: 'Failed to remove item from cart' });
    }
});

// Clear cart
router.delete('/clear/:customerId', async (req, res) => {
    try {
        const { customerId } = req.params;
        
        const [carts] = await promisePool.query(
            'SELECT cart_id FROM carts WHERE customer_id = ? ORDER BY created_at DESC LIMIT 1',
            [customerId]
        );
        
        if (carts.length > 0) {
            await promisePool.query('DELETE FROM cart_items WHERE cart_id = ?', [carts[0].cart_id]);
        }
        
        res.json({ message: 'Cart cleared' });
    } catch (error) {
        console.error('Error clearing cart:', error);
        res.status(500).json({ error: 'Failed to clear cart' });
    }
});

module.exports = router;
