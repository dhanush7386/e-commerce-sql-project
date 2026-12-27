-- Run this file first. It creates a fresh database with 5 tables.
DROP DATABASE IF EXISTS sales_analysis;
CREATE DATABASE sales_analysis;
USE sales_analysis;

CREATE TABLE customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(60) NOT NULL,
    city          VARCHAR(40),
    state         VARCHAR(40),
    signup_date   DATE
);

CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(60) NOT NULL,
    category     VARCHAR(30),
    price        DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id    INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date  DATE,
    status      VARCHAR(20),          -- Delivered, Cancelled or Returned
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    item_id    INT PRIMARY KEY,
    order_id   INT NOT NULL,
    product_id INT NOT NULL,
    quantity   INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE payments (
    payment_id     INT PRIMARY KEY,
    order_id       INT NOT NULL,
    payment_method VARCHAR(30),
    amount         DECIMAL(10,2),
    payment_date   DATE,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
