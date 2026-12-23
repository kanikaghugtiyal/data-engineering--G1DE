c:\Users\PC\OneDrive\Desktop\kanika\Assignment_Kanika\Ecommerce.sql-- E-commerce Order Management SQL Practice
-- PostgreSQL setup script
-- Run this script while connected to the EMPTY ecommerce_db database.
-- This script drops and recreates the six practice tables if they already exist.
SELECT current_database();

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;

-- 1. Customers
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    city VARCHAR(60) NOT NULL,
    signup_date DATE NOT NULL
);

-- 2. Product categories
CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(80) UNIQUE NOT NULL
);

-- 3. Products
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL,
    category_id INT REFERENCES categories(category_id),
    list_price NUMERIC(10,2) NOT NULL,
    is_active BOOLEAN NOT NULL
);

-- 4. Customer orders
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date DATE NOT NULL,
    order_status VARCHAR(20) NOT NULL
        CHECK (order_status IN ('placed', 'shipped', 'delivered', 'cancelled', 'returned'))
);

-- 5. Products included in each order
CREATE TABLE order_items (
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES products(product_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

-- 6. Payment attempts / transactions
CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    payment_date DATE NOT NULL,
    payment_method VARCHAR(20) NOT NULL
        CHECK (payment_method IN ('card', 'upi', 'net_banking', 'cash_on_delivery', 'wallet')),
    amount NUMERIC(10,2) NOT NULL,
    payment_status VARCHAR(20) NOT NULL
        CHECK (payment_status IN ('successful', 'failed', 'refunded', 'pending'))
);

-- Sample customers
-- Customer 10 intentionally has no orders.
INSERT INTO customers (customer_id, customer_name, email, city, signup_date) VALUES
(1, 'Aarav Sharma', 'aarav@example.com', 'Delhi', '2024-01-10'),
(2, 'Diya Verma', 'diya@example.com', 'Mumbai', '2024-02-15'),
(3, 'Kabir Singh', 'kabir@example.com', 'Jaipur', '2024-03-20'),
(4, 'Meera Gupta', 'meera@example.com', 'Pune', '2024-04-05'),
(5, 'Rohan Das', 'rohan@example.com', 'Kolkata', '2024-05-12'),
(6, 'Anaya Patel', 'anaya@example.com', 'Ahmedabad', '2024-06-18'),
(7, 'Ishaan Roy', 'ishaan@example.com', 'Bengaluru', '2024-07-22'),
(8, 'Sara Khan', 'sara@example.com', 'Hyderabad', '2024-08-09'),
(9, 'Vivaan Joshi', 'vivaan@example.com', 'Lucknow', '2024-09-14'),
(10, 'Tara Nair', 'tara@example.com', 'Chennai', '2024-10-01');

-- Categories
INSERT INTO categories (category_id, category_name) VALUES
(1, 'Electronics'),
(2, 'Books'),
(3, 'Clothing'),
(4, 'Home'),
(5, 'Sports');

-- Products
-- Product 15 is intentionally never ordered.
-- Sports products have no delivered sales in this sample.
INSERT INTO products (product_id, product_name, category_id, list_price, is_active) VALUES
(101, 'Wireless Mouse', 1, 800.00, TRUE),
(102, 'Keyboard', 1, 1500.00, TRUE),
(103, 'USB-C Hub', 1, 2200.00, TRUE),
(104, 'SQL for Beginners', 2, 600.00, TRUE),
(105, 'Python Basics', 2, 750.00, TRUE),
(106, 'Data Engineering Guide', 2, 900.00, TRUE),
(107, 'Cotton T-Shirt', 3, 500.00, TRUE),
(108, 'Denim Jeans', 3, 1400.00, TRUE),
(109, 'Desk Lamp', 4, 1100.00, TRUE),
(110, 'Water Bottle', 4, 400.00, TRUE),
(111, 'Yoga Mat', 5, 900.00, TRUE),
(112, 'Skipping Rope', 5, 350.00, TRUE),
(113, 'Bluetooth Speaker', 1, 1800.00, TRUE),
(114, 'Notebook Set', 2, 300.00, TRUE),
(115, 'Running Belt', 5, 650.00, TRUE);

-- Orders across different statuses
INSERT INTO orders (order_id, customer_id, order_date, order_status) VALUES
(1001, 1, '2025-01-05', 'delivered'),
(1002, 1, '2025-01-18', 'delivered'),
(1003, 2, '2025-02-02', 'delivered'),
(1004, 2, '2025-02-14', 'cancelled'),
(1005, 3, '2025-03-01', 'delivered'),
(1006, 3, '2025-03-10', 'shipped'),
(1007, 4, '2025-03-15', 'delivered'),
(1008, 5, '2025-04-01', 'returned'),
(1009, 6, '2025-04-12', 'delivered'),
(1010, 7, '2025-04-20', 'delivered'),
(1011, 8, '2025-05-03', 'placed'),
(1012, 9, '2025-05-11', 'delivered'),
(1013, 1, '2025-05-20', 'delivered'),
(1014, 4, '2025-06-02', 'delivered');

-- Order items: unit_price is the historical purchase price.
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
-- Customer 1: delivered purchases across all five categories
(1001, 101, 2, 750.00),
(1001, 104, 1, 550.00),
(1001, 107, 2, 450.00),
(1001, 109, 1, 1000.00),
(1001, 111, 1, 850.00),
(1002, 102, 1, 1400.00),
(1002, 105, 2, 700.00),
(1002, 108, 1, 1300.00),
(1002, 110, 2, 350.00),
(1002, 112, 1, 300.00),

-- Customer 2
(1003, 101, 1, 750.00),
(1003, 102, 1, 1400.00),
(1004, 113, 1, 1700.00),

-- Customer 3
(1005, 104, 2, 550.00),
(1005, 105, 1, 700.00),
(1005, 114, 2, 280.00),
(1006, 111, 2, 850.00),

-- Customer 4
(1007, 107, 3, 450.00),
(1007, 108, 1, 1300.00),
(1007, 109, 2, 1000.00),
(1014, 101, 1, 750.00),

-- Customer 5: returned order (not counted in delivered revenue)
(1008, 113, 2, 1700.00),

-- Customer 6
(1009, 102, 2, 1400.00),
(1009, 109, 1, 1000.00),

-- Customer 7
(1010, 104, 1, 550.00),
(1010, 110, 3, 350.00),

-- Customer 8: placed order, not delivered
(1011, 112, 1, 300.00),

-- Customer 9
(1012, 105, 2, 700.00),
(1012, 107, 1, 450.00),
(1012, 110, 1, 350.00),

-- Customer 1: another delivered order
(1013, 103, 1, 2100.00),
(1013, 106, 1, 850.00),
(1013, 108, 1, 1300.00);

-- Payment records. Some orders have multiple payment attempts.
INSERT INTO payments (payment_id, order_id, payment_date, payment_method, amount, payment_status) VALUES
(5001, 1001, '2025-01-05', 'upi', 5000.00, 'successful'),
(5002, 1002, '2025-01-18', 'card', 3700.00, 'successful'),
(5003, 1003, '2025-02-02', 'wallet', 2150.00, 'successful'),
(5004, 1004, '2025-02-14', 'upi', 1700.00, 'failed'),
(5005, 1005, '2025-03-01', 'net_banking', 2080.00, 'successful'),
(5006, 1006, '2025-03-10', 'card', 1700.00, 'pending'),
(5007, 1007, '2025-03-15', 'upi', 4000.00, 'successful'),
(5008, 1008, '2025-04-01', 'card', 3400.00, 'refunded'),
(5009, 1009, '2025-04-12', 'cash_on_delivery', 3800.00, 'successful'),
(5010, 1010, '2025-04-20', 'upi', 1600.00, 'successful'),
(5011, 1011, '2025-05-03', 'wallet', 300.00, 'pending'),
(5012, 1012, '2025-05-11', 'card', 1850.00, 'successful'),
(5013, 1013, '2025-05-20', 'upi', 2950.00, 'successful'),
(5014, 1014, '2025-06-02', 'card', 750.00, 'successful');

-- Quick verification: these should return 10, 5, 15, 14, 33 and 14 respectively.
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'categories', COUNT(*) FROM categories
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments;


--Q1. Customers with no orders — Find customers who have never placed an order.
SELECT
    c.customer_id,
    c.customer_name,
    c.email
FROM customers AS c
LEFT JOIN orders AS o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

--Q2. Orders per customer — Find the total number of orders placed by each customer. Include customers with zero
--orders
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers AS c
LEFT JOIN orders AS o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
ORDER BY
    c.customer_id;

--Q3. Revenue by product — Calculate the total sales revenue generated by each product from delivered orders.
SELECT
    p.product_id,
    p.product_name,
    COALESCE(
        SUM(oi.quantity * oi.unit_price),
        0
    ) AS total_revenue
FROM products AS p
LEFT JOIN order_items AS oi
    ON p.product_id = oi.product_id
LEFT JOIN orders AS o
    ON oi.order_id = o.order_id
    AND o.order_status = 'delivered'
GROUP BY
    p.product_id,
    p.product_name
ORDER BY
    total_revenue DESC;

--Q4. Top customers by spending — Find the top 3 customers by total spending on delivered orders.
SELECT
    c.customer_id,
    c.customer_name,
    SUM(oi.quantity * oi.unit_price) AS total_spending
FROM customers AS c
INNER JOIN orders AS o
    ON c.customer_id = o.customer_id
INNER JOIN order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    c.customer_id,
    c.customer_name
ORDER BY
    total_spending DESC
LIMIT 3;

--Q5. Products never ordered — Find products that have never appeared in the order_items table, regardless of
--order status
SELECT
    p.product_id,
    p.product_name,
    p.list_price
FROM products AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items AS oi
    WHERE oi.product_id = p.product_id
);

--Q6. Highest-revenue product per category — Find the product with the highest delivered-order revenue in each
--category. Return ties if multiple products share the highest revenue.

WITH product_revenue AS (
    SELECT
        c.category_id,
        c.category_name,
        p.product_id,
        p.product_name,
        COALESCE(
            SUM(
                CASE
                    WHEN o.order_status = 'delivered'
                    THEN oi.quantity * oi.unit_price
                    ELSE 0
                END
            ),
            0
        ) AS total_revenue
    FROM categories AS c
    INNER JOIN products AS p
        ON c.category_id = p.category_id
    LEFT JOIN order_items AS oi
        ON p.product_id = oi.product_id
    LEFT JOIN orders AS o
        ON oi.order_id = o.order_id
    GROUP BY
        c.category_id,
        c.category_name,
        p.product_id,
        p.product_name
),
ranked_products AS (
    SELECT
        *,
        RANK() OVER (
            PARTITION BY category_id
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM product_revenue
)
SELECT
    category_id,
    category_name,
    product_id,
    product_name,
    total_revenue
FROM ranked_products
WHERE revenue_rank = 1
ORDER BY category_id;

--Q7. Above-average customer spending — Find customers whose total spending on delivered orders is greater
--than the average spending across customers who have at least one delivered order.

WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.customer_name,
        SUM(oi.quantity * oi.unit_price) AS total_spending
    FROM customers AS c
    INNER JOIN orders AS o
        ON c.customer_id = o.customer_id
    INNER JOIN order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY
        c.customer_id,
        c.customer_name
)
SELECT
    customer_id,
    customer_name,
    total_spending
FROM customer_spending
WHERE total_spending > (
    SELECT AVG(total_spending)
    FROM customer_spending
)
ORDER BY total_spending DESC;

--Q8. Most recent order per customer — Find each customer’s most recent order, including its order date and status.
--Include customers who have never placed an order only if you can represent the missing order clearly

WITH ranked_orders AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.order_date,
        o.order_status,
        ROW_NUMBER() OVER (
            PARTITION BY o.customer_id
            ORDER BY o.order_date DESC, o.order_id DESC
        ) AS rn
    FROM orders AS o
)
SELECT
    c.customer_id,
    c.customer_name,
    ro.order_id,
    ro.order_date,
    ro.order_status
FROM customers AS c
LEFT JOIN ranked_orders AS ro
    ON c.customer_id = ro.customer_id
    AND ro.rn = 1
ORDER BY c.customer_id;

--Q9. Customers purchasing from every category — Find customers who have purchased at least one product from
--every product category through delivered orders.

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT p.category_id) AS categories_purchased
FROM customers AS c
INNER JOIN orders AS o
    ON c.customer_id = o.customer_id
INNER JOIN order_items AS oi
    ON o.order_id = oi.order_id
INNER JOIN products AS p
    ON oi.product_id = p.product_id
INNER JOIN categories AS cat
    ON p.category_id = cat.category_id
WHERE o.order_status = 'delivered'
GROUP BY
    c.customer_id,
    c.customer_name
HAVING COUNT(DISTINCT p.category_id) = (
    SELECT COUNT(*)
    FROM categories
)
ORDER BY c.customer_id;

--Q10. Second-highest revenue product per category — Find the second-highest revenue-generating product in
--each category based on delivered orders. Handle ties deliberately; state whether you use ROW_NUMBER, RANK or
--DENSE_RANK.
WITH product_revenue AS (
    SELECT
        c.category_id,
        c.category_name,
        p.product_id,
        p.product_name,
        COALESCE(
            SUM(
                CASE
                    WHEN o.order_status = 'delivered'
                    THEN oi.quantity * oi.unit_price
                    ELSE 0
                END
            ),
            0
        ) AS total_revenue
    FROM categories AS c
    INNER JOIN products AS p
        ON c.category_id = p.category_id
    LEFT JOIN order_items AS oi
        ON p.product_id = oi.product_id
    LEFT JOIN orders AS o
        ON oi.order_id = o.order_id
    GROUP BY
        c.category_id,
        c.category_name,
        p.product_id,
        p.product_name
),
ranked_products AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY category_id
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM product_revenue
)
SELECT
    category_id,
    category_name,
    product_id,
    product_name,
    total_revenue
FROM ranked_products
WHERE revenue_rank = 2
ORDER BY category_id;