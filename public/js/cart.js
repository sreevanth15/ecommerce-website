// Cart Page JavaScript

let cartData = null;

// Load cart
async function loadCart() {
    const user = getCurrentUser();
    
    if (!user) {
        showEmptyState('cart-items', '🛒', 'Your cart is empty', 'Please login to view your cart', 'Login', '/login');
        updateSummary({ items: [], total: 0 });
        return;
    }
    
    showLoading('cart-items');
    
    try {
        const response = await fetch(`${API_URL}/cart/${user.customerId}`);
        cartData = await response.json();
        
        displayCart(cartData);
        updateSummary(cartData);
        updateCartCount();
    } catch (error) {
        console.error('Error loading cart:', error);
        showError('cart-items', 'Failed to load cart');
    }
}

// Display cart items
function displayCart(data) {
    const cartItems = document.getElementById('cart-items');
    
    if (data.items.length === 0) {
        showEmptyState('cart-items', '🛒', 'Your cart is empty', 'Start shopping to add items to your cart', 'Shop Now', '/products');
        return;
    }
    
    cartItems.innerHTML = data.items.map(item => `
        <div class="cart-item">
            <div class="cart-item-image">${item.image_url ? `<img src="${item.image_url}" alt="${item.product_name}">` : '📦'}</div>
            <div class="cart-item-details">
                <h3>${item.product_name}</h3>
                <p>Price: ${formatPrice(item.price)}</p>
                <p class="${item.stock_quantity > 0 ? 'in-stock' : 'out-of-stock'}">
                    ${item.stock_quantity > 0 ? `${item.stock_quantity} in stock` : 'Out of stock'}
                </p>
                <div class="quantity-controls">
                    <button onclick="updateQuantity(${item.cart_item_id}, ${item.quantity - 1})">-</button>
                    <input type="number" value="${item.quantity}" min="1" max="${item.stock_quantity}" 
                           onchange="updateQuantity(${item.cart_item_id}, this.value)" readonly>
                    <button onclick="updateQuantity(${item.cart_item_id}, ${item.quantity + 1})" 
                            ${item.quantity >= item.stock_quantity ? 'disabled' : ''}>+</button>
                </div>
            </div>
            <div class="cart-item-actions">
                <div class="cart-item-price">${formatPrice(item.subtotal)}</div>
                <button onclick="removeFromCart(${item.cart_item_id})" class="btn btn-danger btn-sm">Remove</button>
            </div>
        </div>
    `).join('');
}

// Update cart summary
function updateSummary(data) {
    const subtotal = data.total || 0;
    const tax = subtotal * 0.08;
    const shipping = subtotal > 50 ? 0 : 5.99;
    const total = subtotal + tax + shipping;
    
    document.getElementById('subtotal').textContent = formatPrice(subtotal);
    document.getElementById('tax').textContent = formatPrice(tax);
    document.getElementById('shipping').textContent = subtotal > 50 ? 'FREE' : formatPrice(shipping);
    document.getElementById('total').textContent = formatPrice(total);
}

// Update item quantity
async function updateQuantity(cartItemId, newQuantity) {
    const user = getCurrentUser();
    if (!user) return;
    
    newQuantity = parseInt(newQuantity);
    
    if (newQuantity < 1) {
        if (confirm('Remove this item from cart?')) {
            removeFromCart(cartItemId);
        }
        return;
    }
    
    try {
        const response = await fetch(`${API_URL}/cart/update/${cartItemId}`, {
            method: 'PUT',
            headers: {
                'Content-Type': 'application/json',
                'Authorization': `Bearer ${getAuthToken()}`
            },
            body: JSON.stringify({ quantity: newQuantity })
        });
        
        if (response.ok) {
            loadCart();
        } else {
            alert('Failed to update quantity');
        }
    } catch (error) {
        console.error('Error updating quantity:', error);
        alert('Failed to update quantity');
    }
}

// Remove item from cart
async function removeFromCart(cartItemId) {
    const user = getCurrentUser();
    if (!user) return;
    
    try {
        const response = await fetch(`${API_URL}/cart/remove/${cartItemId}`, {
            method: 'DELETE',
            headers: {
                'Authorization': `Bearer ${getAuthToken()}`
            }
        });
        
        if (response.ok) {
            loadCart();
        } else {
            alert('Failed to remove item');
        }
    } catch (error) {
        console.error('Error removing item:', error);
        alert('Failed to remove item');
    }
}

// Proceed to checkout
function proceedToCheckout() {
    const user = getCurrentUser();
    
    if (!user) {
        alert('Please login to checkout');
        window.location.href = '/login';
        return;
    }
    
    if (!cartData || cartData.items.length === 0) {
        alert('Your cart is empty');
        return;
    }
    
    // For demo purposes, simulate checkout
    if (confirm('This is a demo. Would you like to place this order?')) {
        placeOrder();
    }
}

// Place order (demo)
async function placeOrder() {
    const user = getCurrentUser();
    
    const orderData = {
        customerId: user.customerId,
        shippingAddressId: 1, // Demo address
        billingAddressId: 1,  // Demo address
        paymentMethodId: 1,   // Demo payment method
        shippingMethodId: cartData.total > 50 ? 4 : 1, // Free shipping or standard
        items: cartData.items.map(item => ({
            productId: item.product_id,
            quantity: item.quantity
        }))
    };
    
    try {
        const response = await fetch(`${API_URL}/orders/create`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Authorization': `Bearer ${getAuthToken()}`
            },
            body: JSON.stringify(orderData)
        });
        
        const result = await response.json();
        
        if (response.ok) {
            alert(`Order placed successfully! Order #${result.orderNumber}`);
            window.location.href = '/';
        } else {
            alert(`Failed to place order: ${result.error}`);
        }
    } catch (error) {
        console.error('Error placing order:', error);
        alert('Failed to place order. Please try again.');
    }
}

// Initialize cart page
document.addEventListener('DOMContentLoaded', () => {
    loadCart();
});
