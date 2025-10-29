// Common App Functions
const API_URL = 'http://localhost:3000/api';

// Get current user from localStorage
function getCurrentUser() {
    const userStr = localStorage.getItem('user');
    return userStr ? JSON.parse(userStr) : null;
}

// Get auth token
function getAuthToken() {
    return localStorage.getItem('token');
}

// Set user session
function setUserSession(user, token) {
    localStorage.setItem('user', JSON.stringify(user));
    localStorage.setItem('token', token);
}

// Clear user session
function clearUserSession() {
    localStorage.removeItem('user');
    localStorage.removeItem('token');
}

// Update cart count in header
async function updateCartCount() {
    const user = getCurrentUser();
    if (!user) {
        document.getElementById('cart-count').textContent = '0';
        return;
    }
    
    try {
        const response = await fetch(`${API_URL}/cart/${user.customerId}`);
        const data = await response.json();
        document.getElementById('cart-count').textContent = data.itemCount || 0;
    } catch (error) {
        console.error('Error fetching cart count:', error);
    }
}

// Update auth link in header
function updateAuthLink() {
    const authLink = document.getElementById('auth-link');
    const user = getCurrentUser();
    
    if (user) {
        authLink.textContent = `Hi, ${user.firstName}`;
        authLink.href = '#';
        authLink.onclick = (e) => {
            e.preventDefault();
            if (confirm('Do you want to logout?')) {
                clearUserSession();
                window.location.href = '/';
            }
        };
    } else {
        authLink.textContent = 'Login';
        authLink.href = '/login';
        authLink.onclick = null;
    }
}

// Format price
function formatPrice(price) {
    return `$${parseFloat(price).toFixed(2)}`;
}

// Format rating stars
function formatRating(rating, totalReviews) {
    const stars = '⭐'.repeat(Math.round(rating));
    return `${stars} ${rating.toFixed(1)} (${totalReviews})`;
}

// Show loading spinner
function showLoading(elementId) {
    const element = document.getElementById(elementId);
    if (element) {
        element.innerHTML = '<div class="loading"><div class="spinner"></div></div>';
    }
}

// Show error message
function showError(elementId, message) {
    const element = document.getElementById(elementId);
    if (element) {
        element.innerHTML = `
            <div class="empty-state">
                <div class="empty-state-icon">⚠️</div>
                <h3>Error</h3>
                <p>${message}</p>
            </div>
        `;
    }
}

// Show empty state
function showEmptyState(elementId, icon, title, message, buttonText, buttonLink) {
    const element = document.getElementById(elementId);
    if (element) {
        element.innerHTML = `
            <div class="empty-state">
                <div class="empty-state-icon">${icon}</div>
                <h3>${title}</h3>
                <p>${message}</p>
                ${buttonText ? `<a href="${buttonLink}" class="btn btn-primary">${buttonText}</a>` : ''}
            </div>
        `;
    }
}

// Add to cart function
async function addToCart(productId, quantity = 1) {
    const user = getCurrentUser();
    
    if (!user) {
        alert('Please login to add items to cart');
        window.location.href = '/login';
        return;
    }
    
    try {
        const response = await fetch(`${API_URL}/cart/add`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Authorization': `Bearer ${getAuthToken()}`
            },
            body: JSON.stringify({
                customerId: user.customerId,
                productId: productId,
                quantity: quantity
            })
        });
        
        if (response.ok) {
            alert('Item added to cart!');
            updateCartCount();
        } else {
            alert('Failed to add item to cart');
        }
    } catch (error) {
        console.error('Error adding to cart:', error);
        alert('Failed to add item to cart');
    }
}

// Initialize app on page load
document.addEventListener('DOMContentLoaded', () => {
    updateAuthLink();
    updateCartCount();
});
