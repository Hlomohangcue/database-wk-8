-- =============================================
-- Library Management System Database
-- Week 8 Database Assignment
-- =============================================

-- Create the database
CREATE DATABASE LibraryManagementSystem;
USE LibraryManagementSystem;

-- =============================================
-- TABLE CREATION WITH CONSTRAINTS
-- =============================================

-- 1. Authors Table
CREATE TABLE Authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    nationality VARCHAR(50),
    email VARCHAR(100) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Categories Table
CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Publishers Table
CREATE TABLE Publishers (
    publisher_id INT AUTO_INCREMENT PRIMARY KEY,
    publisher_name VARCHAR(100) NOT NULL UNIQUE,
    address TEXT,
    phone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
    website VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Books Table
CREATE TABLE Books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    publication_year YEAR,
    pages INT CHECK (pages > 0),
    language VARCHAR(30) DEFAULT 'English',
    summary TEXT,
    publisher_id INT,
    category_id INT NOT NULL,
    total_copies INT NOT NULL DEFAULT 1 CHECK (total_copies > 0),
    available_copies INT NOT NULL DEFAULT 1 CHECK (available_copies >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Key Constraints
    CONSTRAINT fk_books_publisher FOREIGN KEY (publisher_id) REFERENCES Publishers(publisher_id) ON DELETE SET NULL,
    CONSTRAINT fk_books_category FOREIGN KEY (category_id) REFERENCES Categories(category_id) ON DELETE RESTRICT,
    
    -- Check Constraint
    CONSTRAINT chk_available_copies CHECK (available_copies <= total_copies)
);

-- 5. Book_Authors Table (Many-to-Many relationship between Books and Authors)
CREATE TABLE Book_Authors (
    book_id INT,
    author_id INT,
    author_role ENUM('Primary Author', 'Co-Author', 'Editor', 'Translator') DEFAULT 'Primary Author',
    
    -- Composite Primary Key
    PRIMARY KEY (book_id, author_id),
    
    -- Foreign Key Constraints
    CONSTRAINT fk_book_authors_book FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE,
    CONSTRAINT fk_book_authors_author FOREIGN KEY (author_id) REFERENCES Authors(author_id) ON DELETE CASCADE
);

-- 6. Members Table
CREATE TABLE Members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    address TEXT,
    date_of_birth DATE,
    membership_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    membership_type ENUM('Student', 'Faculty', 'Public') NOT NULL DEFAULT 'Public',
    status ENUM('Active', 'Suspended', 'Expired') NOT NULL DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Check Constraint for age verification
    CONSTRAINT chk_member_age CHECK (DATEDIFF(CURRENT_DATE, date_of_birth) >= 5475) -- At least 15 years old
);

-- 7. Staff Table
CREATE TABLE Staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    position VARCHAR(50) NOT NULL,
    hire_date DATE NOT NULL,
    salary DECIMAL(10,2) CHECK (salary > 0),
    status ENUM('Active', 'On Leave', 'Terminated') NOT NULL DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 8. Transactions Table (Book Borrowing/Returning)
CREATE TABLE Transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    staff_id INT NOT NULL,
    transaction_type ENUM('Borrow', 'Return', 'Renew') NOT NULL,
    transaction_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    due_date DATE,
    return_date DATE,
    fine_amount DECIMAL(8,2) DEFAULT 0.00 CHECK (fine_amount >= 0),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Key Constraints
    CONSTRAINT fk_transactions_member FOREIGN KEY (member_id) REFERENCES Members(member_id) ON DELETE RESTRICT,
    CONSTRAINT fk_transactions_book FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE RESTRICT,
    CONSTRAINT fk_transactions_staff FOREIGN KEY (staff_id) REFERENCES Staff(staff_id) ON DELETE RESTRICT,
    
    -- Check Constraints
    CONSTRAINT chk_return_after_transaction CHECK (return_date IS NULL OR return_date >= transaction_date),
    CONSTRAINT chk_due_after_transaction CHECK (due_date IS NULL OR due_date >= transaction_date)
);

-- 9. Reservations Table
CREATE TABLE Reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    reservation_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    expiry_date DATE NOT NULL,
    status ENUM('Active', 'Fulfilled', 'Cancelled', 'Expired') NOT NULL DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Key Constraints
    CONSTRAINT fk_reservations_member FOREIGN KEY (member_id) REFERENCES Members(member_id) ON DELETE CASCADE,
    CONSTRAINT fk_reservations_book FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE,
    
    -- Unique constraint to prevent duplicate active reservations
    CONSTRAINT uk_active_reservation UNIQUE (member_id, book_id, status),
    
    -- Check Constraint
    CONSTRAINT chk_expiry_after_reservation CHECK (expiry_date > reservation_date)
);

-- 10. Fines Table
CREATE TABLE Fines (
    fine_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT NOT NULL UNIQUE,
    amount DECIMAL(8,2) NOT NULL CHECK (amount > 0),
    reason VARCHAR(200) NOT NULL,
    fine_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    payment_date DATE,
    payment_method ENUM('Cash', 'Card', 'Online', 'Waived') DEFAULT NULL,
    status ENUM('Unpaid', 'Paid', 'Waived') NOT NULL DEFAULT 'Unpaid',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Key Constraint (One-to-One with Transactions)
    CONSTRAINT fk_fines_transaction FOREIGN KEY (transaction_id) REFERENCES Transactions(transaction_id) ON DELETE CASCADE,
    
    -- Check Constraint
    CONSTRAINT chk_payment_after_fine CHECK (payment_date IS NULL OR payment_date >= fine_date)
);

-- =============================================
-- INDEXES FOR PERFORMANCE OPTIMIZATION
-- =============================================

-- Indexes on commonly searched columns
CREATE INDEX idx_books_title ON Books(title);
CREATE INDEX idx_books_isbn ON Books(isbn);
CREATE INDEX idx_members_email ON Members(email);
CREATE INDEX idx_transactions_date ON Transactions(transaction_date);
CREATE INDEX idx_authors_name ON Authors(last_name, first_name);

-- =============================================
-- SAMPLE DATA INSERTION (OPTIONAL)
-- =============================================

-- Insert Categories
INSERT INTO Categories (category_name, description) VALUES
('Fiction', 'Fictional literature including novels and short stories'),
('Non-Fiction', 'Factual books including biographies, history, and science'),
('Science', 'Scientific literature and research publications'),
('Technology', 'Books about computer science, engineering, and technology'),
('History', 'Historical books and documentaries'),
('Biography', 'Life stories of notable individuals');

-- Insert Publishers
INSERT INTO Publishers (publisher_name, address, phone, email, website) VALUES
('Penguin Random House', '1745 Broadway, New York, NY 10019', '+1-212-782-9000', 'info@penguinrandomhouse.com', 'www.penguinrandomhouse.com'),
('HarperCollins', '195 Broadway, New York, NY 10007', '+1-212-207-7000', 'info@harpercollins.com', 'www.harpercollins.com'),
('McGraw-Hill Education', '2 Penn Plaza, New York, NY 10121', '+1-212-904-2000', 'info@mheducation.com', 'www.mheducation.com');

-- Insert Authors
INSERT INTO Authors (first_name, last_name, birth_date, nationality, email) VALUES
('George', 'Orwell', '1903-06-25', 'British', 'george.orwell@email.com'),
('J.K.', 'Rowling', '1965-07-31', 'British', 'jk.rowling@email.com'),
('Stephen', 'King', '1947-09-21', 'American', 'stephen.king@email.com'),
('Agatha', 'Christie', '1890-09-15', 'British', 'agatha.christie@email.com');

-- =============================================
-- DATABASE SCHEMA SUMMARY
-- =============================================
/*
RELATIONSHIPS IMPLEMENTED:

1. ONE-TO-MANY RELATIONSHIPS:
   - Publishers → Books (One publisher can publish many books)
   - Categories → Books (One category can have many books)
   - Members → Transactions (One member can have many transactions)
   - Members → Reservations (One member can have many reservations)
   - Staff → Transactions (One staff member can process many transactions)
   - Books → Transactions (One book can have many transaction records)
   - Books → Reservations (One book can be reserved many times)

2. MANY-TO-MANY RELATIONSHIPS:
   - Books ↔ Authors (through Book_Authors table)
   - A book can have multiple authors, an author can write multiple books

3. ONE-TO-ONE RELATIONSHIPS:
   - Transactions → Fines (One transaction can have at most one fine)

CONSTRAINTS IMPLEMENTED:
- PRIMARY KEY: Every table has a primary key
- FOREIGN KEY: Proper referential integrity with appropriate CASCADE/RESTRICT actions
- NOT NULL: Essential fields cannot be null
- UNIQUE: Email addresses, ISBN numbers, etc. must be unique
- CHECK: Data validation (positive numbers, logical date relationships)
- DEFAULT: Default values for status fields and timestamps

This schema provides a comprehensive library management system that can:
- Track books, authors, publishers, and categories
- Manage member registrations and staff information
- Process book borrowing, returning, and renewals
- Handle reservations for unavailable books
- Calculate and track fines for overdue books
- Maintain transaction history and audit trails