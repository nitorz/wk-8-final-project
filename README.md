# 🛒 E-Commerce Store Database Schema

## Overview
This project contains a **relational database schema** for an e-commerce store, written in **MySQL/MariaDB**.  
It models core entities like **users, products, orders, payments, reviews, and shipments**, with proper **constraints, relationships, and indexes** for data integrity and performance.

The schema is defined in [`ecommerce_db.sql`](./ecommerce_db.sql).

---

## Features
- **User Management**  
  - `users` for accounts with secure password storage  
  - `addresses` with support for multiple billing/shipping addresses  

- **Product Catalog**  
  - `products` with supplier links  
  - `categories` with hierarchical structure (via `parent_id`)  
  - `product_categories` for many-to-many product/category relationships  
  - `inventory` for stock control and reorder levels  

- **Order Management**  
  - `orders` with status tracking  
  - `order_items` for per-order product details  
  - `payments` linked to orders with multiple payment methods  
  - `shipments` to track delivery progress  

- **Customer Engagement**  
  - `reviews` for product ratings and feedback  

- **Data Integrity**  
  - Foreign key constraints with cascading rules  
  - Check constraints (e.g., non-negative prices, rating between 1–5)  
  - Unique indexes for email, SKU, tracking numbers  

- **Indexes for Performance**  
  - On product names, orders by user/date, and inventory lookups  

---

## Getting Started

### 1. Requirements
- MySQL 8+ or MariaDB 10+
- SQL client (e.g., MySQL CLI, phpMyAdmin, DBeaver)

### 2. Installation
Run the schema file in your MySQL/MariaDB environment:

```bash
mysql -u root -p < ecommerce_db.sql
