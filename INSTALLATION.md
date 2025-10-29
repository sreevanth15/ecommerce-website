# 🚀 INSTALLATION & SETUP GUIDE

## Step-by-Step Installation

### Step 1: Prerequisites

Make sure you have the following installed:

1. **Node.js (v16 or higher)**
   - Download from: https://nodejs.org/
   - Verify: `node --version`

2. **MySQL (v8.0 or higher)**
   - Download from: https://dev.mysql.com/downloads/mysql/
   - Verify: `mysql --version`

3. **npm (comes with Node.js)**
   - Verify: `npm --version`

### Step 2: Install Dependencies

```bash
cd /Users/sreevanthsv/Desktop/ecomm
npm install
```

This will install:
- express (web framework)
- mysql2 (MySQL driver)
- bcrypt (password hashing)
- jsonwebtoken (authentication)
- cors (cross-origin requests)
- dotenv (environment variables)
- And other dependencies...

### Step 3: Configure Environment

1. Copy the example environment file:
```bash
cp .env.example .env
```

2. Edit `.env` with your settings:
```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=YOUR_MYSQL_PASSWORD_HERE
DB_NAME=ecommerce_db
DB_PORT=3306

PORT=3000
NODE_ENV=development

JWT_SECRET=change_this_to_random_string_12345
SESSION_SECRET=change_this_too_67890
```

### Step 4: Set Up Database

**Option A: Automated Setup (Recommended)**
```bash
chmod +x setup.sh
./setup.sh
```
Enter your MySQL username and password when prompted.

**Option B: Manual Setup**
```bash
# Login to MySQL
mysql -u root -p

# Create database
CREATE DATABASE ecommerce_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ecommerce_db;

# Run schema
source schema.sql;

# Insert sample data
source insert_data.sql;

# Create views
source views.sql;

# Exit MySQL
exit;
```

### Step 5: Start the Application

**Development Mode (with auto-reload):**
```bash
npm run dev
```

**Production Mode:**
```bash
npm start
```

### Step 6: Access the Application

Open your browser and go to:
```
http://localhost:3000
```

## 🎯 Quick Start (All-in-One)

```bash
# Navigate to project directory
cd /Users/sreevanthsv/Desktop/ecomm

# Make start script executable
chmod +x start.sh

# Run the quick start script
./start.sh
```

The script will guide you through the entire setup process.

## 📱 Using the Application

### 1. Register an Account
- Click "Login" in the navigation
- Click "Register here"
- Fill in your details
- Submit the form

### 2. Browse Products
- Go to "Products" page
- Use filters to narrow down results
- Search for specific products
- Click on products to view details

### 3. Add to Cart
- Click "Add to Cart" on any product
- Adjust quantities as needed
- View cart by clicking "Cart" in navigation

### 4. Checkout
- Go to your cart
- Review items and total
- Click "Proceed to Checkout"
- Confirm your order

## 🔧 Common Commands

```bash
# Install dependencies
npm install

# Start development server
npm run dev

# Start production server
npm start

# Set up database
./setup.sh

# Make scripts executable
chmod +x setup.sh start.sh
```

## 📊 Database Access

### Via Command Line
```bash
mysql -u root -p ecommerce_db
```

### Run Sample Queries
```bash
mysql -u root -p ecommerce_db < queries.sql
```

### View All Tables
```sql
USE ecommerce_db;
SHOW TABLES;
```

### View Sample Data
```sql
-- View products
SELECT * FROM products LIMIT 10;

-- View customers
SELECT * FROM customers;

-- View orders
SELECT * FROM vw_order_details;
```

## 🎨 Customization

### Change Port
Edit `.env`:
```env
PORT=8080
```

### Add Your Logo
Replace the emoji in navigation:
```html
<!-- In all HTML files -->
<h1>🛒 ShopHub</h1>
<!-- Change to -->
<h1><img src="/logo.png" alt="Logo"> ShopHub</h1>
```

### Modify Colors
Edit `public/css/style.css`:
```css
:root {
    --primary-color: #your-color-here;
    --secondary-color: #your-color-here;
}
```

## 🐛 Troubleshooting

### Error: "Cannot connect to database"
**Solution:**
1. Check MySQL is running: `mysql -u root -p`
2. Verify credentials in `.env`
3. Make sure database exists: `SHOW DATABASES;`

### Error: "Port 3000 is already in use"
**Solution:**
```bash
# Find process using port 3000
lsof -ti:3000

# Kill the process
lsof -ti:3000 | xargs kill -9

# Or change port in .env
PORT=8080
```

### Error: "npm: command not found"
**Solution:**
Install Node.js from https://nodejs.org/

### Error: "Access denied for user"
**Solution:**
1. Check MySQL password in `.env`
2. Make sure MySQL user has permissions:
```sql
GRANT ALL PRIVILEGES ON ecommerce_db.* TO 'root'@'localhost';
FLUSH PRIVILEGES;
```

### Products Not Showing
**Solution:**
1. Check if sample data is loaded: `SELECT COUNT(*) FROM products;`
2. Check browser console for errors (F12)
3. Verify API is running: http://localhost:3000/api/products

### Can't Login
**Solution:**
1. Register a new account (sample passwords are hashed)
2. Check browser console for errors
3. Verify database connection

## 📝 Testing Checklist

- [ ] Server starts without errors
- [ ] Home page loads
- [ ] Products page shows products
- [ ] Can register new account
- [ ] Can login with account
- [ ] Can add products to cart
- [ ] Cart shows correct items
- [ ] Can update cart quantities
- [ ] Can place order
- [ ] Database has sample data

## 🚀 Next Steps

After successful installation:

1. **Explore the Code**
   - Backend: `server.js` and `routes/` folder
   - Frontend: `public/` folder
   - Database: `schema.sql`, `queries.sql`, `views.sql`

2. **Customize the Design**
   - Edit `public/css/style.css`
   - Modify HTML templates in `public/`

3. **Add Features**
   - See PROJECT_README.md for feature ideas
   - Check out the TODO list in the project

4. **Deploy to Production**
   - Set up a VPS or cloud server
   - Configure nginx as reverse proxy
   - Enable HTTPS with Let's Encrypt
   - Set up automated backups

## 💡 Tips

- Use `npm run dev` during development (auto-reloads on changes)
- Check `queries.sql` for useful database queries
- Use database views for complex reports
- Keep `.env` file secure (never commit to git)
- Review API endpoints in `routes/` folder

## 📚 Additional Resources

- [Express.js Documentation](https://expressjs.com/)
- [MySQL Documentation](https://dev.mysql.com/doc/)
- [Node.js Best Practices](https://github.com/goldbergyoni/nodebestpractices)

---

Need help? Check the troubleshooting section or review the code comments!

Happy coding! 🎉
