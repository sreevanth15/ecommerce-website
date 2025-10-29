const express = require('express');
const router = express.Router();
const { promisePool } = require('../config/database');

// Get all products with filtering and pagination
router.get('/', async (req, res) => {
    try {
        const { category, minPrice, maxPrice, search, featured, page = 1, limit = 12 } = req.query;
        const offset = (page - 1) * limit;
        
        let query = `
            SELECT 
                p.product_id,
                p.product_name,
                p.sku,
                p.description,
                p.price,
                p.stock_quantity,
                p.rating,
                p.total_reviews,
                p.brand,
                p.featured,
                c.category_name,
                (SELECT image_url FROM product_images WHERE product_id = p.product_id AND is_primary = TRUE LIMIT 1) as primary_image
            FROM products p
            JOIN categories c ON p.category_id = c.category_id
            WHERE p.is_active = TRUE
        `;
        
        const params = [];
        
        if (category) {
            query += ' AND c.category_id = ?';
            params.push(category);
        }
        
        if (minPrice) {
            query += ' AND p.price >= ?';
            params.push(minPrice);
        }
        
        if (maxPrice) {
            query += ' AND p.price <= ?';
            params.push(maxPrice);
        }
        
        if (search) {
            query += ' AND (p.product_name LIKE ? OR p.description LIKE ?)';
            params.push(`%${search}%`, `%${search}%`);
        }
        
        if (featured === 'true') {
            query += ' AND p.featured = TRUE';
        }
        
        query += ' ORDER BY p.product_id DESC LIMIT ? OFFSET ?';
        params.push(parseInt(limit), parseInt(offset));
        
        const [products] = await promisePool.query(query, params);
        
        // Get total count for pagination
        let countQuery = 'SELECT COUNT(*) as total FROM products p JOIN categories c ON p.category_id = c.category_id WHERE p.is_active = TRUE';
        const countParams = [];
        
        if (category) {
            countQuery += ' AND c.category_id = ?';
            countParams.push(category);
        }
        
        const [countResult] = await promisePool.query(countQuery, countParams);
        const total = countResult[0].total;
        
        res.json({
            products,
            pagination: {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
                pages: Math.ceil(total / limit)
            }
        });
    } catch (error) {
        console.error('Error fetching products:', error);
        res.status(500).json({ error: 'Failed to fetch products' });
    }
});

// Get single product by ID
router.get('/:id', async (req, res) => {
    try {
        const { id } = req.params;
        
        const [products] = await promisePool.query(`
            SELECT 
                p.*,
                c.category_name,
                c.category_id
            FROM products p
            JOIN categories c ON p.category_id = c.category_id
            WHERE p.product_id = ? AND p.is_active = TRUE
        `, [id]);
        
        if (products.length === 0) {
            return res.status(404).json({ error: 'Product not found' });
        }
        
        const product = products[0];
        
        // Get product images
        const [images] = await promisePool.query(
            'SELECT * FROM product_images WHERE product_id = ? ORDER BY is_primary DESC, display_order',
            [id]
        );
        
        product.images = images;
        
        // Get product reviews
        const [reviews] = await promisePool.query(`
            SELECT 
                r.*,
                CONCAT(c.first_name, ' ', c.last_name) as customer_name
            FROM reviews r
            JOIN customers c ON r.customer_id = c.customer_id
            WHERE r.product_id = ? AND r.is_approved = TRUE
            ORDER BY r.created_at DESC
            LIMIT 10
        `, [id]);
        
        product.reviews = reviews;
        
        res.json(product);
    } catch (error) {
        console.error('Error fetching product:', error);
        res.status(500).json({ error: 'Failed to fetch product' });
    }
});

// Get featured products
router.get('/featured/list', async (req, res) => {
    try {
        const [products] = await promisePool.query(`
            SELECT 
                p.product_id,
                p.product_name,
                p.price,
                p.rating,
                p.total_reviews,
                c.category_name,
                (SELECT image_url FROM product_images WHERE product_id = p.product_id AND is_primary = TRUE LIMIT 1) as primary_image
            FROM products p
            JOIN categories c ON p.category_id = c.category_id
            WHERE p.featured = TRUE AND p.is_active = TRUE
            ORDER BY p.rating DESC
            LIMIT 8
        `);
        
        res.json(products);
    } catch (error) {
        console.error('Error fetching featured products:', error);
        res.status(500).json({ error: 'Failed to fetch featured products' });
    }
});

module.exports = router;
