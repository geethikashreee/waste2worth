-- =============================================
-- WASTE2WORTH DATABASE SCHEMA
-- MySQL 8.0+
-- File: database/schema.sql
-- =============================================

CREATE DATABASE IF NOT EXISTS waste2worth;
USE waste2worth;

-- 1. USERS
CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(15),
    role ENUM('Consumer', 'Trader', 'Admin') NOT NULL,
    address TEXT,
    city VARCHAR(100),
    pincode VARCHAR(10),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. CONSUMER PROFILE
CREATE TABLE Consumer_Profile (
    consumer_id INT PRIMARY KEY,
    organization_name VARCHAR(150),
    consumer_type VARCHAR(100),
    FOREIGN KEY (consumer_id) REFERENCES Users(user_id)
);

-- 3. TRADER
CREATE TABLE Trader (
    trader_id INT PRIMARY KEY,
    business_name VARCHAR(150) NOT NULL,
    business_type VARCHAR(100),
    gstin VARCHAR(20),
    verification_status ENUM('Pending', 'Verified', 'Rejected') DEFAULT 'Pending',
    FOREIGN KEY (trader_id) REFERENCES Users(user_id)
);

-- 4. WASTE CATEGORIES
CREATE TABLE Waste_Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- 5. WASTE LISTINGS
CREATE TABLE Waste_Listings (
    listing_id INT AUTO_INCREMENT PRIMARY KEY,
    consumer_id INT NOT NULL,
    category_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    quantity DECIMAL(10,2) NOT NULL,
    unit VARCHAR(20) NOT NULL,
    material_condition VARCHAR(50),
    price DECIMAL(10,2),
    pickup_address TEXT,
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    available_from DATE,
    status ENUM('Available', 'Reserved', 'Sold', 'Removed') DEFAULT 'Available',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CHECK (quantity > 0),
    CHECK (price IS NULL OR price >= 0),
    CHECK (latitude IS NULL OR latitude BETWEEN -90 AND 90),
    CHECK (longitude IS NULL OR longitude BETWEEN -180 AND 180),
    FOREIGN KEY (consumer_id) REFERENCES Users(user_id),
    FOREIGN KEY (category_id) REFERENCES Waste_Categories(category_id)
);

-- 6. LISTING IMAGES
CREATE TABLE Listing_Images (
    image_id INT AUTO_INCREMENT PRIMARY KEY,
    listing_id INT NOT NULL,
    image_url TEXT NOT NULL,
    FOREIGN KEY (listing_id) REFERENCES Waste_Listings(listing_id) ON DELETE CASCADE
);

-- 7. TRADER REQUIREMENTS
CREATE TABLE Trader_Requirements (
    requirement_id INT AUTO_INCREMENT PRIMARY KEY,
    trader_id INT NOT NULL,
    category_id INT NOT NULL,
    min_quantity DECIMAL(10,2),
    max_quantity DECIMAL(10,2),
    preferred_price DECIMAL(10,2),
    preferred_location VARCHAR(150),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (min_quantity IS NULL OR min_quantity >= 0),
    CHECK (max_quantity IS NULL OR max_quantity >= 0),
    CHECK (preferred_price IS NULL OR preferred_price >= 0),
    CHECK (min_quantity IS NULL OR max_quantity IS NULL OR min_quantity <= max_quantity),
    FOREIGN KEY (trader_id) REFERENCES Trader(trader_id),
    FOREIGN KEY (category_id) REFERENCES Waste_Categories(category_id)
);

-- 8. PURCHASE REQUESTS
CREATE TABLE Purchase_Requests (
    request_id INT AUTO_INCREMENT PRIMARY KEY,
    listing_id INT NOT NULL,
    trader_id INT NOT NULL,
    requested_quantity DECIMAL(10,2) NOT NULL,
    offered_price DECIMAL(10,2) NOT NULL,
    status ENUM('Pending', 'Accepted', 'Rejected', 'Negotiating') DEFAULT 'Pending',
    request_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (requested_quantity > 0),
    CHECK (offered_price >= 0),
    FOREIGN KEY (listing_id) REFERENCES Waste_Listings(listing_id),
    FOREIGN KEY (trader_id) REFERENCES Trader(trader_id)
);

-- 9. NEGOTIATIONS
CREATE TABLE Negotiations (
    negotiation_id INT AUTO_INCREMENT PRIMARY KEY,
    request_id INT NOT NULL,
    offered_by INT NOT NULL,
    offered_price DECIMAL(10,2) NOT NULL,
    message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (offered_price >= 0),
    FOREIGN KEY (request_id) REFERENCES Purchase_Requests(request_id),
    FOREIGN KEY (offered_by) REFERENCES Users(user_id)
);

-- 10. TRANSACTIONS
CREATE TABLE Transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    request_id INT NOT NULL UNIQUE,
    final_price DECIMAL(10,2) NOT NULL,
    transaction_status ENUM('Pending', 'Confirmed', 'Completed', 'Cancelled') DEFAULT 'Pending',
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (final_price >= 0),
    FOREIGN KEY (request_id) REFERENCES Purchase_Requests(request_id)
);

-- 11. PAYMENTS
CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50),
    payment_reference VARCHAR(150) UNIQUE,
    payment_status ENUM('Pending', 'Paid', 'Failed', 'Refunded') DEFAULT 'Pending',
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (amount >= 0),
    FOREIGN KEY (transaction_id) REFERENCES Transactions(transaction_id)
);

-- 12. PICKUP DETAILS
CREATE TABLE Pickup_Details (
    pickup_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT NOT NULL UNIQUE,
    pickup_address TEXT NOT NULL,
    pickup_date DATE,
    pickup_status ENUM('Scheduled', 'In Progress', 'Completed', 'Cancelled') DEFAULT 'Scheduled',
    FOREIGN KEY (transaction_id) REFERENCES Transactions(transaction_id)
);

-- 13. SAVED LISTINGS
CREATE TABLE Saved_Listings (
    saved_id INT AUTO_INCREMENT PRIMARY KEY,
    trader_id INT NOT NULL,
    listing_id INT NOT NULL,
    saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (trader_id, listing_id),
    FOREIGN KEY (trader_id) REFERENCES Trader(trader_id),
    FOREIGN KEY (listing_id) REFERENCES Waste_Listings(listing_id)
);

-- 14. NOTIFICATIONS
CREATE TABLE Notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    message TEXT NOT NULL,
    notification_type VARCHAR(50),
    read_status BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- 15. REVIEWS
CREATE TABLE Reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT NOT NULL,
    reviewer_id INT NOT NULL,
    rating INT NOT NULL,
    feedback TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (rating BETWEEN 1 AND 5),
    UNIQUE (transaction_id, reviewer_id),
    FOREIGN KEY (transaction_id) REFERENCES Transactions(transaction_id),
    FOREIGN KEY (reviewer_id) REFERENCES Users(user_id)
);

-- 16. ENVIRONMENTAL IMPACT
CREATE TABLE Environmental_Impact (
    impact_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT NOT NULL UNIQUE,
    waste_quantity DECIMAL(10,2) NOT NULL,
    unit VARCHAR(20) NOT NULL,
    estimated_co2_saved DECIMAL(12,2),
    impact_description TEXT,
    CHECK (waste_quantity > 0),
    CHECK (estimated_co2_saved IS NULL OR estimated_co2_saved >= 0),
    FOREIGN KEY (transaction_id) REFERENCES Transactions(transaction_id)
);

-- 17. AI RECOMMENDATIONS
CREATE TABLE AI_Recommendations (
    recommendation_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    listing_id INT NOT NULL,
    recommendation_score DECIMAL(5,2),
    recommendation_reason TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (recommendation_score IS NULL OR recommendation_score BETWEEN 0 AND 100),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (listing_id) REFERENCES Waste_Listings(listing_id)
);

-- DEFAULT WASTE CATEGORIES
INSERT INTO Waste_Categories (category_name, description)
VALUES
('Plastic', 'Plastic bottles and packaging'),
('Paper', 'Paper and cardboard waste'),
('Metal', 'Iron, aluminium and scrap metal'),
('Glass', 'Glass bottles and containers'),
('E-Waste', 'Electronic waste materials'),
('Textile', 'Fabric and textile scraps'),
('Organic', 'Biodegradable organic waste'),
('Agricultural', 'Agricultural waste materials'),
('Industrial', 'Reusable industrial by-products');
