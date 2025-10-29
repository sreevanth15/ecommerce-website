const express = require('express');
const router = express.Router();
const { promisePool } = require('../config/database');

// Get all categories
router.get('/', async (req, res) => {
    try {
        const [categories] = await promisePool.query(`
            SELECT 
                c.*,
                pc.category_name as parent_category_name,
                COUNT(p.product_id) as product_count
            FROM categories c
            LEFT JOIN categories pc ON c.parent_category_id = pc.category_id
            LEFT JOIN products p ON c.category_id = p.category_id AND p.is_active = TRUE
            WHERE c.is_active = TRUE
            GROUP BY c.category_id
            ORDER BY c.category_name
        `);
        
        res.json(categories);
    } catch (error) {
        console.error('Error fetching categories:', error);
        res.status(500).json({ error: 'Failed to fetch categories' });
    }
});

// Get category by ID with products
router.get('/:id', async (req, res) => {
    try {
        const { id } = req.params;
        
        const [categories] = await promisePool.query(
            'SELECT * FROM categories WHERE category_id = ? AND is_active = TRUE',
            [id]
        );
        
        if (categories.length === 0) {
            return res.status(404).json({ error: 'Category not found' });
        }
        
        const category = categories[0];
        
        // Get products in this category
        const [products] = await promisePool.query(`
            SELECT 
                p.product_id,
                p.product_name,
                p.price,
                p.rating,
                p.stock_quantity,
                (SELECT image_url FROM product_images WHERE product_id = p.product_id AND is_primary = TRUE LIMIT 1) as primary_image
            FROM products p
            WHERE p.category_id = ? AND p.is_active = TRUE
            ORDER BY p.product_name
        `, [id]);
        
        category.products = products;
        
        res.json(category);
    } catch (error) {
        console.error('Error fetching category:', error);
        res.status(500).json({ error: 'Failed to fetch category' });
    }
});

module.exports = router;
