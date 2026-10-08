-- 1. Database Creation
CREATE DATABASE IF NOT EXISTS bank_db;
USE bank_db;

-- 2. Drop existing tables if re-importing (Foreign Key order wise)
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS users;

-- 3. Users Table Creation
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00
);

-- 4. Transactions Table Creation (Passbook & Activity Log)
CREATE TABLE transactions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    type ENUM('DEPOSIT', 'WITHDRAW') NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_transaction 
        FOREIGN KEY (user_id) 
        REFERENCES users(id) 
        ON DELETE CASCADE
);

-- 5. Initial Seed Data (local demo users only)
-- Passwords are PBKDF2-HMAC-SHA256 hashes. Change/remove these before deployment.
INSERT INTO users (username, password, full_name, balance) VALUES
('akhil', 'C4EyAuOUKAN6sti47qzubg==:LF7tohnWFhGNGHYpwNUueXYo+1jkylr7h0pStbsZw88=', 'Akhil Pathak', 50000.00),
('admin', 'ez1KTn3N0cwfy39psY+1DA==:7tnn5e7R/aaXwt4+ENsmET78ziQUo1JgsP1s29CfN8I=', 'Branch Manager', 125000.00);

-- 6. Initial Sample Transactions (Optional - Passbook preview ke liye)
INSERT INTO transactions (user_id, type, amount, timestamp) VALUES
(1, 'DEPOSIT', 50000.00, NOW() - INTERVAL 2 DAY),
(1, 'WITHDRAW', 2000.00, NOW() - INTERVAL 1 DAY),
(1, 'DEPOSIT', 5000.00, NOW());
