-- =====================================================================
-- E-COMMERCE STORE DATABASE SCHEMA
-- File: ecommerce_db.sql
-- Purpose: Full relational schema with constraints and relationships
-- MySQL / MariaDB syntax
-- =====================================================================

-- Drop the database if it already exists (safe reset)
DROP DATABASE IF EXISTS ecommerce_store;
CREATE DATABASE ecommerce_store
  CHARACTER SET = 'utf8mb4'
  COLLATE = 'utf8mb4_unicode_ci';

USE ecommerce_store;

-- ---------------------------------------------------------------------
-- Table: users
-- Stores customer / user accounts
-- ---------------------------------------------------------------------
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL, -- store a secure salted hash
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone VARCHAR(30),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Table: addresses
-- One user can have multiple addresses (billing, shipping, etc.)
-- ---------------------------------------------------------------------
CREATE TABLE addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    label VARCHAR(50), -- e.g., "Home", "Work"
    street VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(30),
    country VARCHAR(100),
    is_default BOOLEAN DEFAULT FALSE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Table: suppliers
-- Suppliers/manufacturers of products
-- ---------------------------------------------------------------------
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    contact_name VARCHAR(150),
    contact_email VARCHAR(255),
    phone VARCHAR(50),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Table: categories
-- Product categories (hierarchical via parent_id)
-- ---------------------------------------------------------------------
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    description TEXT,
    parent_id INT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_id) REFERENCES categories(category_id)
      ON DELETE SET NULL
      ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Table: products
-- Core product catalog
-- ---------------------------------------------------------------------
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(64) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    supplier_id INT NULL,
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    active BOOLEAN DEFAULT TRUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
      ON DELETE SET NULL
      ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Table: product_categories
-- Many-to-many between products and categories
-- ---------------------------------------------------------------------
CREATE TABLE product_categories (
    product_id INT NOT NULL,
    category_id INT NOT NULL,
    PRIMARY KEY (product_id, category_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Table: inventory
-- Track stock per product (simplified)
-- ---------------------------------------------------------------------
CREATE TABLE inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL UNIQUE,
    quantity_in_stock INT NOT NULL DEFAULT 0 CHECK (quantity_in_stock >= 0),
    reorder_level INT NOT NULL DEFAULT 0,
    last_restocked DATETIME,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Table: orders
-- One order per purchase; order_status uses ENUM for clarity
-- ---------------------------------------------------------------------
CREATE TABLE orders (
    order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('PENDING','PAID','PROCESSING','SHIPPED','DELIVERED','CANCELLED','REFUNDED') NOT NULL DEFAULT 'PENDING',
    shipping_address_id INT,
    billing_address_id INT,
    total_amount DECIMAL(12,2) DEFAULT 0 CHECK (total_amount >= 0),
    payment_id BIGINT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
      ON DELETE RESTRICT
      ON UPDATE CASCADE,
    FOREIGN KEY (shipping_address_id) REFERENCES addresses(address_id)
      ON DELETE SET NULL
      ON UPDATE CASCADE,
    FOREIGN KEY (billing_address_id) REFERENCES addresses(address_id)
      ON DELETE SET NULL
      ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Table: order_items
-- Items in each order - composite PK (order_id, product_id)
-- ---------------------------------------------------------------------
CREATE TABLE order_items (
    order_id BIGINT NOT NULL,
    product_id INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0), -- price at time of order
    quantity INT NOT NULL CHECK (quantity > 0),
    discount DECIMAL(10,2) DEFAULT 0 CHECK (discount >= 0),
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
      ON DELETE RESTRICT
      ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Table: payments
-- Payment records and statuses
-- ---------------------------------------------------------------------
CREATE TABLE payments (
    payment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT NOT NULL UNIQUE, -- one payment record per order (simplified)
    user_id INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL CHECK (amount >= 0),
    method ENUM('CREDIT_CARD','PAYPAL','BANK_TRANSFER','CASH') NOT NULL,
    status ENUM('INITIATED','COMPLETED','FAILED','REFUNDED') NOT NULL DEFAULT 'INITIATED',
    transaction_reference VARCHAR(255),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
      ON DELETE RESTRICT
      ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Table: reviews
-- Product reviews by users
-- ---------------------------------------------------------------------
CREATE TABLE reviews (
    review_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    user_id INT NOT NULL,
    rating TINYINT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    title VARCHAR(255),
    body TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY ux_user_product_review (product_id, user_id), -- one review per user/product
    FOREIGN KEY (product_id) REFERENCES products(product_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Optional: shipment table
-- ---------------------------------------------------------------------
CREATE TABLE shipments (
    shipment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT NOT NULL,
    shipped_at DATETIME,
    carrier VARCHAR(100),
    tracking_number VARCHAR(255) UNIQUE,
    status ENUM('CREATED','IN_TRANSIT','DELIVERED','FAILED','RETURNED') DEFAULT 'CREATED',
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Index recommendations (improve read performance)
-- ---------------------------------------------------------------------
CREATE INDEX idx_products_name ON products(name(50));
CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_inventory_product ON inventory(product_id);

-- ---------------------------------------------------------------------
-- Example seed data (small) - optional but helpful for quick tests
-- Comment out or remove these INSERTs in production
-- ---------------------------------------------------------------------
INSERT INTO users (email, password_hash, first_name, last_name, phone)
VALUES ('alice@example.com','<hashed_pw>','Alice','Wonder','+123456789'),
       ('bob@example.com','<hashed_pw>','Bob','Builder','+198765432');

INSERT INTO addresses (user_id, label, street, city, state, postal_code, country, is_default)
VALUES (1,'Home','123 Main St','Nairobi','Nairobi County','00100','Kenya', TRUE),
       (2,'Work','50 Industrial Ave','Mombasa','Mombasa County','80100','Kenya', TRUE);

INSERT INTO suppliers (name, contact_name, contact_email, phone)
VALUES ('Acme Electronics','John Supplier','supply@acme.co','+254700111222');

INSERT INTO categories (name, description)
VALUES ('Electronics','Electronic devices and accessories'), ('Computers','Desktops and laptops');

INSERT INTO products (sku, name, description, supplier_id, unit_price)
VALUES ('SKU-1000','Laptop Model A','Lightweight laptop',1, 799.99),
       ('SKU-2000','Wireless Mouse','Ergonomic mouse',1, 29.99);

INSERT INTO product_categories (product_id, category_id)
VALUES (1,1),(1,2),(2,1);

INSERT INTO inventory (product_id, quantity_in_stock, reorder_level)
VALUES (1, 50, 5), (2, 200, 50);

-- Create a sample order
INSERT INTO orders (user_id, shipping_address_id, billing_address_id, total_amount, status)
VALUES (1, 1, 1, 829.98, 'PAID');

-- Link items
INSERT INTO order_items (order_id, product_id, unit_price, quantity, discount)
VALUES (1, 1, 799.99, 1, 0), (1, 2, 29.99, 1, 0);

-- Payment
INSERT INTO payments (order_id, user_id, amount, method, status, transaction_reference)
VALUES (1, 1, 829.98, 'CREDIT_CARD', 'COMPLETED', 'TXN12345');

-- ---------------------------------------------------------------------
-- End of schema
-- ---------------------------------------------------------------------
