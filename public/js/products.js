// Products Page JavaScript

let currentPage = 1;
let currentFilters = {};
let categories = [];

// Load categories for filters
async function loadCategoryFilters() {
    try {
        const response = await fetch(`${API_URL}/categories`);
        categories = await response.json();
        
        const categoryFilters = document.getElementById('category-filters');
        categoryFilters.innerHTML = categories.map(cat => `
            <label>
                <input type="checkbox" value="${cat.category_id}" onchange="applyFilters()">
                ${cat.category_name} (${cat.product_count})
            </label>
        `).join('');
    } catch (error) {
        console.error('Error loading categories:', error);
    }
}

// Load products with filters
async function loadProducts(page = 1) {
    showLoading('products-grid');
    
    try {
        const params = new URLSearchParams({
            page: page,
            limit: 12,
            ...currentFilters
        });
        
        const response = await fetch(`${API_URL}/products?${params}`);
        const data = await response.json();
        
        displayProducts(data.products);
        displayPagination(data.pagination);
    } catch (error) {
        console.error('Error loading products:', error);
        showError('products-grid', 'Failed to load products');
    }
}

// Display products
function displayProducts(products) {
    const productsGrid = document.getElementById('products-grid');
    
    if (products.length === 0) {
        showEmptyState('products-grid', '🔍', 'No Products Found', 'Try adjusting your filters or search terms', 'Clear Filters', '#');
        return;
    }
    
    productsGrid.innerHTML = products.map(product => {
        const stockStatus = product.stock_quantity > 0 ? 'in-stock' : 'out-of-stock';
        const stockText = product.stock_quantity > 0 ? 'In Stock' : 'Out of Stock';
        
        return `
            <div class="product-card">
                <div class="product-image">${product.primary_image ? `<img src="${product.primary_image}" alt="${product.product_name}">` : '📦'}</div>
                <div class="product-info">
                    <div class="product-category">${product.category_name}</div>
                    <h3 class="product-name">${product.product_name}</h3>
                    ${product.rating > 0 ? `<div class="product-rating">${formatRating(product.rating, product.total_reviews)}</div>` : ''}
                    <div class="product-price">${formatPrice(product.price)}</div>
                    <div class="product-stock ${stockStatus}">${stockText}</div>
                    <button 
                        onclick="addToCart(${product.product_id})" 
                        class="btn btn-primary btn-block"
                        ${product.stock_quantity === 0 ? 'disabled' : ''}>
                        ${product.stock_quantity > 0 ? 'Add to Cart' : 'Out of Stock'}
                    </button>
                </div>
            </div>
        `;
    }).join('');
}

// Display pagination
function displayPagination(pagination) {
    const paginationDiv = document.getElementById('pagination');
    
    if (!pagination || pagination.pages <= 1) {
        paginationDiv.innerHTML = '';
        return;
    }
    
    const buttons = [];
    
    // Previous button
    buttons.push(`
        <button 
            onclick="changePage(${pagination.page - 1})" 
            ${pagination.page === 1 ? 'disabled' : ''}>
            Previous
        </button>
    `);
    
    // Page numbers
    for (let i = 1; i <= pagination.pages; i++) {
        if (i === 1 || i === pagination.pages || (i >= pagination.page - 1 && i <= pagination.page + 1)) {
            buttons.push(`
                <button 
                    onclick="changePage(${i})" 
                    ${i === pagination.page ? 'class="active"' : ''}>
                    ${i}
                </button>
            `);
        } else if (i === pagination.page - 2 || i === pagination.page + 2) {
            buttons.push('<span>...</span>');
        }
    }
    
    // Next button
    buttons.push(`
        <button 
            onclick="changePage(${pagination.page + 1})" 
            ${pagination.page === pagination.pages ? 'disabled' : ''}>
            Next
        </button>
    `);
    
    paginationDiv.innerHTML = buttons.join('');
}

// Change page
function changePage(page) {
    currentPage = page;
    loadProducts(page);
    window.scrollTo({ top: 0, behavior: 'smooth' });
}

// Apply filters
function applyFilters() {
    currentFilters = {};
    
    // Get selected categories
    const selectedCategories = Array.from(
        document.querySelectorAll('#category-filters input:checked')
    ).map(input => input.value);
    
    if (selectedCategories.length > 0) {
        currentFilters.category = selectedCategories[0]; // API supports single category
    }
    
    // Get price range
    const minPrice = document.getElementById('min-price').value;
    const maxPrice = document.getElementById('max-price').value;
    
    if (minPrice) currentFilters.minPrice = minPrice;
    if (maxPrice) currentFilters.maxPrice = maxPrice;
    
    // Get featured filter
    if (document.getElementById('featured-only').checked) {
        currentFilters.featured = 'true';
    }
    
    // Get search term
    const search = document.getElementById('search-input').value.trim();
    if (search) {
        currentFilters.search = search;
    }
    
    currentPage = 1;
    loadProducts(1);
}

// Clear filters
function clearFilters() {
    document.querySelectorAll('#category-filters input:checked').forEach(input => {
        input.checked = false;
    });
    document.getElementById('min-price').value = '';
    document.getElementById('max-price').value = '';
    document.getElementById('featured-only').checked = false;
    document.getElementById('search-input').value = '';
    
    currentFilters = {};
    loadProducts(1);
}

// Check for category from URL
function checkURLParams() {
    const urlParams = new URLSearchParams(window.location.search);
    const category = urlParams.get('category');
    
    if (category) {
        currentFilters.category = category;
        // Check the category checkbox
        const checkbox = document.querySelector(`#category-filters input[value="${category}"]`);
        if (checkbox) checkbox.checked = true;
    }
}

// Initialize products page
document.addEventListener('DOMContentLoaded', () => {
    loadCategoryFilters().then(() => {
        checkURLParams();
        loadProducts(1);
    });
});
