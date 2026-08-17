
/*
    Silver Layer Schema

    Purpose:
        Define the structured relational tables used in the Silver layer.

    The Silver layer converts the raw JSONB data stored in Bronze
    into structured tables with defined columns and data types.

    Tables:
        - silver.users
        - silver.products
        - silver.carts

    Data Source:
        Bronze layer

    Transformation:
        SQL / JSONB extraction
*/


-- ============================================================
-- Create Silver Users Table
-- ============================================================
-- Stores structured user information extracted from
-- the raw user JSON payload in the Bronze layer.

CREATE TABLE IF NOT EXISTS silver.users (
    user_id INT PRIMARY KEY,
    first_name TEXT,
    last_name TEXT,
    maiden_name TEXT,
    age INT,
    gender TEXT,
    email TEXT,
    phone TEXT,
    username TEXT,
    birth_date DATE,
    blood_group TEXT,
    height DECIMAL(5,2),
    weight DECIMAL(5,2),
    eye_color TEXT,
    hair_color TEXT,
    hair_type TEXT,
    ip_address TEXT,
    university TEXT,
    ein TEXT,
    ssn TEXT,
    role TEXT,
    load_timestamp TIMESTAMP
);


-- ============================================================
-- Create Silver Products Table
-- ============================================================
-- Stores structured product catalogue information extracted
-- from the raw product JSON payload in the Bronze layer.

CREATE TABLE IF NOT EXISTS silver.products (
    product_id INT PRIMARY KEY,
    title TEXT,
    description TEXT,
    category TEXT,
    brand TEXT,
    sku TEXT,
    price NUMERIC(10,2),
    discount_percentage NUMERIC(5,2),
    rating NUMERIC(3,2),
    stock INT,
    minimum_order_quantity INT,
    weight NUMERIC(6,2),
    warranty_information TEXT,
    shipping_information TEXT,
    availability_status TEXT,
    return_policy TEXT,
    thumbnail TEXT,
    load_timestamp TIMESTAMP
);


-- ============================================================
-- Create Silver Carts Table
-- ============================================================
-- Stores cart-level transactional information extracted
-- from the raw cart JSON payload in the Bronze layer.

CREATE TABLE IF NOT EXISTS silver.carts (
    cart_id INT PRIMARY KEY,
    user_id INT,
    total NUMERIC(10,2),
    discounted_total NUMERIC(10,2),
    total_products INT,
    total_quantity INT,
    load_timestamp TIMESTAMP
);

-- ============================================================
-- Create Silver Cart Products Table
-- ============================================================
-- Stores item-level transactional information extracted
-- from the raw cart JSON payload in the Bronze layer.
CREATE TABLE IF NOT EXISTS silver.cart_products (
    cart_id INT,
    product_id INT,
    product_name varchar(255),
    price NUMERIC,
    thumbnail varchar(255)
);
