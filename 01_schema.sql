-- Drops and recreates the sales_analysis database with 5 tables (MySQL 8.0+).
DROP DATABASE IF EXISTS sales_analysis;
CREATE DATABASE sales_analysis;
USE sales_analysis;

CREATE TABLE customers (
    customer_id   INT          PRIMARY KEY,
    customer_name VARCHAR(60)  NOT NULL,
    city          VARCHAR(40)  NOT NULL,
    state         VARCHAR(40)  NOT NULL,
    signup_date   DATE         NOT NULL
);

CREATE TABLE products (
    product_id   INT           PRIMARY KEY,
    product_name VARCHAR(60)   NOT NULL,
    category     VARCHAR(30)   NOT NULL,
    price        DECIMAL(10,2) NOT NULL CHECK (price > 0)
);

CREATE TABLE orders (
    order_id    INT         PRIMARY KEY,
    customer_id INT         NOT NULL,
    order_date  DATE        NOT NULL,
    status      VARCHAR(20) NOT NULL CHECK (status IN ('Delivered', 'Cancelled', 'Returned')),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

CREATE TABLE order_items (
    item_id    INT           PRIMARY KEY,
    order_id   INT           NOT NULL,
    product_id INT           NOT NULL,
    quantity   INT           NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    CONSTRAINT fk_order_items_order   FOREIGN KEY (order_id)   REFERENCES orders (order_id),
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id) REFERENCES products (product_id)
);

CREATE TABLE payments (
    payment_id     INT           PRIMARY KEY,
    order_id       INT           NOT NULL UNIQUE,
    payment_method VARCHAR(30)   NOT NULL,
    amount         DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    payment_date   DATE          NOT NULL,
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders (order_id)
);

CREATE INDEX idx_orders_status_date ON orders (status, order_date);
