# 🛒 Full-Stack E-Commerce Website

A complete, production-ready e-commerce platform with MySQL database, Node.js/Express backend API, and responsive frontend.

## 🚀 Quick Start

### Prerequisites
- Node.js 16+ and npm
- MySQL 8.0+
- Git (optional)

### Installation

1. **Clone or navigate to the project directory**
```bash
cd /Users/sreevanthsv/Desktop/ecomm
```

2. **Install dependencies**
```bash
npm install
```

3. **Set up environment variables**
```bash
cp .env.example .env
# Edit .env with your MySQL credentials
```

4. **Set up the database**
```bash
# Option 1: Using the setup script (macOS/Linux)
chmod +x setup.sh
./setup.sh

# Option 2: Manual setup
mysql -u root -p
CREATE DATABASE ecommerce_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ecommerce_db;
source schema.sql;
source insert_data.sql;
source views.sql;
exit;
```

5. **Start the server**
```bash
# Development mode with auto-reload
npm run dev

# Production mode
npm start
```

6. **Open your browser**
```
http://localhost:3000
```

## 📁 Project Structure

```
ecomm/
├── config/
│   └── database.js          # MySQL connection configuration
├── routes/
│   ├── products.js          # Product API routes
│   ├── categories.js        # Category API routes
│   ├── customers.js         # Customer & auth API routes
│   ├── cart.js              # Shopping cart API routes
│   ├── orders.js            # Order management API routes
│   └── reviews.js           # Review API routes
├── public/
│   ├── index.html           # Home page
│   ├── products.html        # Products listing page
│   ├── cart.html            # Shopping cart page
│   ├── login.html           # Login page
│   ├── register.html        # Registration page
│   ├── css/
│   │   └── style.css        # Main stylesheet
│   └── js/
│       ├── app.js           # Common functions
│       ├── home.js          # Home page logic
│       ├── products.js      # Products page logic
│       ├── cart.js          # Cart page logic
│       └── auth.js          # Authentication logic
├── schema.sql               # Database schema
├── insert_data.sql          # Sample data
├── views.sql                # Database views
├── queries.sql              # Example queries
├── server.js                # Express server entry point
├── package.json             # Node.js dependencies
├── .env.example             # Environment variables template
└── README.md                # This file
```

## 🎯 Features

### Backend (Node.js + Express)
- ✅ RESTful API architecture
- ✅ MySQL database with connection pooling
- ✅ JWT-based authentication
- ✅ Password hashing with bcrypt
- ✅ Transaction management for orders
- ✅ Input validation
- ✅ Error handling
- ✅ CORS enabled

### Frontend (HTML/CSS/JavaScript)
- ✅ Responsive design (mobile-friendly)
- ✅ Modern UI with CSS Grid & Flexbox
- ✅ Client-side routing
- ✅ Local storage for session management
- ✅ Dynamic content loading
- ✅ Real-time cart updates
- ✅ Product filtering and search
- ✅ Pagination

### Database Features
- ✅ 12 normalized tables
- ✅ Foreign key constraints
- ✅ Indexes for performance
- ✅ 20+ pre-built views
- ✅ Triggers for rating updates
- ✅ Sample data included

## 📚 API Endpoints

### Products
- `GET /api/products` - Get all products (with filtering)
- `GET /api/products/:id` - Get single product
- `GET /api/products/featured/list` - Get featured products

### Categories
- `GET /api/categories` - Get all categories
- `GET /api/categories/:id` - Get category with products

### Customers
- `POST /api/customers/register` - Register new customer
- `POST /api/customers/login` - Login
- `GET /api/customers/:id` - Get customer profile
- `GET /api/customers/:id/orders` - Get customer orders

### Cart
- `GET /api/cart/:customerId` - Get cart
- `POST /api/cart/add` - Add item to cart
- `PUT /api/cart/update/:cartItemId` - Update quantity
- `DELETE /api/cart/remove/:cartItemId` - Remove item
- `DELETE /api/cart/clear/:customerId` - Clear cart

### Orders
- `POST /api/orders/create` - Create new order
- `GET /api/orders/:id` - Get order details
- `GET /api/orders/customer/:customerId` - Get customer orders
- `PUT /api/orders/:id/status` - Update order status

### Reviews
- `GET /api/reviews/product/:productId` - Get product reviews
- `POST /api/reviews/submit` - Submit review

## 🔧 Configuration

### Environment Variables (.env)
```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=ecommerce_db
DB_PORT=3306

PORT=3000
NODE_ENV=development

JWT_SECRET=your_secret_key_here
SESSION_SECRET=your_session_secret_here
```

### Database Configuration
Edit `config/database.js` to customize connection settings.

## 🎨 Frontend Pages

### 1. Home Page (`/`)
- Hero section
- Category browsing
- Featured products
- Feature highlights

### 2. Products Page (`/products`)
- Product grid with images
- Category filters
- Price range filters
- Search functionality
- Pagination

### 3. Shopping Cart (`/cart`)
- Cart items with quantity controls
- Order summary
- Tax and shipping calculation
- Checkout button

### 4. Login/Register (`/login`, `/register`)
- User authentication
- Form validation
- Session management

## 🗃️ Database Schema

### Core Tables
- **customers** - User accounts
- **products** - Product catalog
- **categories** - Product categorization
- **orders** - Customer orders
- **order_items** - Order line items
- **cart** - Shopping carts
- **cart_items** - Cart contents
- **reviews** - Product reviews
- **addresses** - Shipping/billing addresses
- **payment_methods** - Payment options
- **shipping_methods** - Shipping options
- **product_images** - Product images

See `README.md` in the database section for detailed schema documentation.

## 🔒 Security Features

- Password hashing with bcrypt
- JWT token authentication
- SQL injection prevention (parameterized queries)
- XSS protection
- CORS configuration
- Input validation

## 📊 Sample Data

The database includes:
- 8 sample customers
- 25+ products across 6 categories
- 8 completed orders
- Product reviews and ratings
- Multiple payment and shipping methods

### Demo Login Credentials
```
Email: john.doe@email.com
Password: password (hashed in database)
```

Note: You'll need to register a new account as passwords are hashed.

## 🧪 Testing the Application

### 1. Browse Products
- Navigate to http://localhost:3000
- Click "Shop Now" or "Products" in navigation
- Filter by category or price range
- Search for products

### 2. Shopping Cart
- Add products to cart (requires login)
- Update quantities
- Remove items
- View order summary

### 3. User Authentication
- Register a new account at `/register`
- Login at `/login`
- Session persists across page refreshes

### 4. Place Order
- Add items to cart
- Go to cart page
- Click "Proceed to Checkout"
- Confirm order (demo mode)

## 📈 Performance Optimization

- Database connection pooling
- Indexed columns for fast queries
- Lazy loading of images
- Pagination for large datasets
- Cached static assets

## 🛠️ Development

### Run in Development Mode
```bash
npm run dev
```
Uses nodemon for auto-reload on file changes.

### Database Queries
See `queries.sql` for 23+ example queries including:
- Customer analytics
- Product performance
- Sales reports
- Inventory management
- Abandoned cart analysis

### Database Views
See `views.sql` for 20+ pre-built views:
- Product catalog
- Customer summaries
- Sales analytics
- Order details
- Inventory reports

## 🚢 Production Deployment

### Environment Setup
1. Set `NODE_ENV=production` in `.env`
2. Use strong JWT_SECRET
3. Configure production database
4. Enable HTTPS
5. Set up reverse proxy (nginx)

### Security Checklist
- [ ] Change all default passwords
- [ ] Use environment variables for secrets
- [ ] Enable HTTPS
- [ ] Set up firewall rules
- [ ] Regular security updates
- [ ] Database backups
- [ ] Rate limiting
- [ ] Input sanitization

## 🤝 Contributing

Feel free to fork, modify, and expand this project for your needs.

## 📝 License

MIT License - feel free to use for personal or commercial projects.

## 💡 Future Enhancements

Potential features to add:
- [ ] Product image upload
- [ ] Admin dashboard
- [ ] Email notifications
- [ ] Payment gateway integration (Stripe, PayPal)
- [ ] Order tracking
- [ ] Wishlist functionality
- [ ] Product recommendations
- [ ] Advanced search with filters
- [ ] Customer reviews moderation
- [ ] Inventory alerts
- [ ] Sales analytics dashboard
- [ ] Multi-language support
- [ ] Social media integration
- [ ] Gift cards
- [ ] Discount codes/coupons

## 🐛 Troubleshooting

### Database Connection Error
- Check MySQL is running: `mysql -u root -p`
- Verify credentials in `.env`
- Ensure database exists: `SHOW DATABASES;`

### Port Already in Use
- Change PORT in `.env`
- Kill process: `lsof -ti:3000 | xargs kill -9`

### Can't Add to Cart
- Ensure you're logged in
- Check browser console for errors
- Verify API endpoint is running

### Products Not Loading
- Check database has sample data
- Verify API endpoint: http://localhost:3000/api/products
- Check browser console for errors

## 📞 Support

For issues or questions:
1. Check the troubleshooting section
2. Review the code comments
3. Check browser console for errors
4. Review server logs

---

**Built with ❤️ for modern e-commerce**

Happy coding! 🚀
