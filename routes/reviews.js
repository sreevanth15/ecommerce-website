const express = require('express');
const router = express.Router();
const { promisePool } = require('../config/database');

// Get reviews for a product
router.get('/product/:productId', async (req, res) => {
    try {
        const { productId } = req.params;
        
        const [reviews] = await promisePool.query(`
            SELECT 
                r.*,
                CONCAT(c.first_name, ' ', SUBSTRING(c.last_name, 1, 1), '.') as customer_name
            FROM reviews r
            JOIN customers c ON r.customer_id = c.customer_id
            WHERE r.product_id = ? AND r.is_approved = TRUE
            ORDER BY r.created_at DESC
        `, [productId]);
        
        res.json(reviews);
    } catch (error) {
        console.error('Error fetching reviews:', error);
        res.status(500).json({ error: 'Failed to fetch reviews' });
    }
});

// Submit a review
router.post('/submit', async (req, res) => {
    try {
        const { productId, customerId, orderId, rating, title, reviewText } = req.body;
        
        // Check if customer has already reviewed this product
        const [existing] = await promisePool.query(
            'SELECT review_id FROM reviews WHERE product_id = ? AND customer_id = ?',
            [productId, customerId]
        );
        
        if (existing.length > 0) {
            return res.status(400).json({ error: 'You have already reviewed this product' });
        }
        
        // Check if this is a verified purchase
        let isVerifiedPurchase = false;
        if (orderId) {
            const [orderCheck] = await promisePool.query(
                `SELECT oi.order_item_id FROM order_items oi
                 JOIN orders o ON oi.order_id = o.order_id
                 WHERE o.order_id = ? AND o.customer_id = ? AND oi.product_id = ?`,
                [orderId, customerId, productId]
            );
            isVerifiedPurchase = orderCheck.length > 0;
        }
        
        const [result] = await promisePool.query(
            `INSERT INTO reviews (product_id, customer_id, order_id, rating, title, review_text, is_verified_purchase, is_approved)
             VALUES (?, ?, ?, ?, ?, ?, ?, TRUE)`,
            [productId, customerId, orderId, rating, title, reviewText, isVerifiedPurchase]
        );
        
        res.status(201).json({
            message: 'Review submitted successfully',
            reviewId: result.insertId
        });
    } catch (error) {
        console.error('Error submitting review:', error);
        res.status(500).json({ error: 'Failed to submit review' });
    }
});

module.exports = router;
