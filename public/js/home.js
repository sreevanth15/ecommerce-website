// Home Page JavaScript

// Load categories
async function loadCategories() {
    try {
        const response = await fetch(`${API_URL}/categories`);
        const categories = await response.json();
        
        const categoriesGrid = document.getElementById('categories-grid');
        
        if (categories.length === 0) {
            categoriesGrid.innerHTML = '<p>No categories available</p>';
            return;
        }
        
        categoriesGrid.innerHTML = categories
            .filter(cat => !cat.parent_category_id) // Only show top-level categories
            .slice(0, 6) // Limit to 6 categories
            .map(category => `
                <div class="category-card" onclick="window.location.href='/products?category=${category.category_id}'">
                    <div class="category-icon" style="font-size: 3rem;">📦</div>
                    <h3>${category.category_name}</h3>
                    <p>${category.product_count} products</p>
                </div>
            `).join('');
    } catch (error) {
        console.error('Error loading categories:', error);
    }
}

// Load featured products
async function loadFeaturedProducts() {
    showLoading('featured-products');
    
    try {
        const response = await fetch(`${API_URL}/products/featured/list`);
        const products = await response.json();
        
        const productsGrid = document.getElementById('featured-products');
        
        if (products.length === 0) {
            showEmptyState('featured-products', '📦', 'No Featured Products', 'Check back soon for our featured products!');
            return;
        }
        
        productsGrid.innerHTML = products.map(product => `
            <div class="product-card" onclick="viewProduct(${product.product_id})">
                <div class="product-image">${product.primary_image ? `<img src="${product.primary_image}" alt="${product.product_name}">` : '📦'}</div>
                <div class="product-info">
                    <div class="product-category">${product.category_name}</div>
                    <h3 class="product-name">${product.product_name}</h3>
                    ${product.rating > 0 ? `<div class="product-rating">${formatRating(product.rating, product.total_reviews)}</div>` : ''}
                    <div class="product-price">${formatPrice(product.price)}</div>
                    <button onclick="event.stopPropagation(); addToCart(${product.product_id})" class="btn btn-primary btn-block">
                        Add to Cart
                    </button>
                </div>
            </div>
        `).join('');
    } catch (error) {
        console.error('Error loading featured products:', error);
        showError('featured-products', 'Failed to load featured products');
    }
}

// View product details
function viewProduct(productId) {
    window.location.href = `/product.html?id=${productId}`;
}

// Initialize home page
document.addEventListener('DOMContentLoaded', () => {
    loadCategories();
    loadFeaturedProducts();
});
