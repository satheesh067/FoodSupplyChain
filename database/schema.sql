-- Create database
CREATE DATABASE IF NOT EXISTS foodchain_supply;
USE foodchain_supply;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('farmer', 'retailer', 'distributor', 'customer') NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Crops table
CREATE TABLE IF NOT EXISTS crops (
    id INT AUTO_INCREMENT PRIMARY KEY,
    farmer_id INT NOT NULL,
    current_owner_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    quantity DECIMAL(10,2) NOT NULL,
    unit VARCHAR(20) DEFAULT 'kg',
    price_per_unit DECIMAL(10,2) NOT NULL,
    image_path VARCHAR(255),
    category ENUM('vegetables', 'fruits', 'grains', 'dairy', 'meat') DEFAULT 'vegetables',
    status ENUM('available', 'sold', 'shipped', 'delivered') DEFAULT 'available',
    harvest_date DATE,
    expiry_date DATE,
    location VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (farmer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (current_owner_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Transactions table (Blockchain records)
CREATE TABLE IF NOT EXISTS transactions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    crop_id INT NOT NULL,
    from_user_id INT NOT NULL,
    to_user_id INT NOT NULL,
    transaction_type ENUM('farmer_to_retailer', 'retailer_to_distributor', 'distributor_to_customer'),
    quantity DECIMAL(10,2) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    block_hash VARCHAR(255) UNIQUE NOT NULL,
    previous_hash VARCHAR(255) NOT NULL,
    FOREIGN KEY (crop_id) REFERENCES crops(id) ON DELETE CASCADE,
    FOREIGN KEY (from_user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (to_user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_block_hash (block_hash),
    INDEX idx_crop_id (crop_id)
);

-- Blocks table (Additional blockchain storage)
CREATE TABLE IF NOT EXISTS blocks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    block_index INT NOT NULL,
    timestamp DATETIME NOT NULL,
    action VARCHAR(100) NOT NULL,
    data_json JSON NOT NULL,
    previous_hash VARCHAR(255) NOT NULL,
    hash VARCHAR(255) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert sample data
INSERT INTO users (name, email, password_hash, role, phone, address) VALUES
('John Farmer', 'farmer@example.com', '$2b$12$LQv3c1yqBNWR2S1dY2c6E.FLpLc8OZ5XvR8YbY9rY5YzY5YzY5Yz', 'farmer', '1234567890', 'Farm Address, Country'),
('Retail Store', 'retailer@example.com', '$2b$12$LQv3c1yqBNWR2S1dY2c6E.FLpLc8OZ5XvR8YbY9rY5YzY5YzY5Yz', 'retailer', '1234567891', 'Retail Store Address'),
('Distributor Co', 'distributor@example.com', '$2b$12$LQv3c1yqBNWR2S1dY2c6E.FLpLc8OZ5XvR8YbY9rY5YzY5YzY5Yz', 'distributor', '1234567892', 'Distribution Center'),
('Customer User', 'customer@example.com', '$2b$12$LQv3c1yqBNWR2S1dY2c6E.FLpLc8OZ5XvR8YbY9rY5YzY5YzY5Yz', 'customer', '1234567893', 'Customer Address');