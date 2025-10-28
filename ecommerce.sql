-- =========================================
-- E-COMMERCE DATABASE CREATION SCRIPT
-- =========================================

-- 1️⃣ Create the database
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- =========================================
-- 2️⃣ Create Tables
-- =========================================

-- Customers table
CREATE TABLE IF NOT EXISTS customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    address VARCHAR(255)
);

-- Products table
CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    description VARCHAR(255)
);

-- Orders table
CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- =========================================
-- 3️⃣ Insert Sample Data
-- =========================================

-- Insert customers
INSERT INTO customers (name, email, address) VALUES
('Alice', 'alice@example.com', 'New York'),
('Bob', 'bob@example.com', 'Los Angeles'),
('Charlie', 'charlie@example.com', 'Chicago');

-- Insert products
INSERT INTO products (name, price, description) VALUES
('Product A', 30.00, 'Wireless Mouse'),
('Product B', 55.00, 'Mechanical Keyboard'),
('Product C', 40.00, 'USB-C Hub'),
('Product D', 80.00, 'Bluetooth Speaker');

-- Insert orders
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, CURDATE() - INTERVAL 10 DAY, 120.00),
(2, CURDATE() - INTERVAL 25 DAY, 200.00),
(3, CURDATE() - INTERVAL 45 DAY, 90.00),
(1, CURDATE() - INTERVAL 5 DAY, 180.00);

-- =========================================
-- 4️⃣ Queries
-- =========================================

-- 4.1 Retrieve all customers who have placed an order in the last 30 days
SELECT DISTINCT c.*
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= CURDATE() - INTERVAL 30 DAY;

-- 4.2 Get the total amount of all orders placed by each customer
SELECT c.name, SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name;

-- 4.3 Update the price of Product C to 45.00
UPDATE products
SET price = 45.00
WHERE name = 'Product C';

-- 4.4 Add a new column 'discount' to the products table
ALTER TABLE products
ADD COLUMN discount DECIMAL(5,2) DEFAULT 0.00;

-- 4.5 Retrieve the top 3 products with the highest price
SELECT name, price
FROM products
ORDER BY price DESC
LIMIT 3;

-- =========================================
-- 5️⃣ Normalization (Order Items Table)
-- =========================================

-- Create order_items table
CREATE TABLE IF NOT EXISTS order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT DEFAULT 1,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Insert order items data
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
(1, 1, 2, 30.00),
(1, 2, 1, 55.00),
(2, 3, 2, 45.00),
(4, 4, 1, 80.00);

-- =========================================
-- 6️⃣ Queries Using Normalized Data
-- =========================================

-- 6.1 Get the names of customers who have ordered Product A
SELECT DISTINCT c.name
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
WHERE p.name = 'Product A';

-- 6.2 Join orders and customers to retrieve customer's name and order date
SELECT o.id AS order_id, c.name AS customer_name, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.id;

-- 6.3 Retrieve orders with a total amount greater than 150.00
SELECT *
FROM orders
WHERE total_amount > 150.00;

-- 6.4 Retrieve the average total of all orders
SELECT AVG(total_amount) AS average_order_total
FROM orders;

-- =========================================
-- ✅ END OF SCRIPT
-- =========================================
