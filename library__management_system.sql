-- Library Management System Database


-- Create the database
DROP DATABASE IF EXISTS library_management;
CREATE DATABASE library_management;
USE library_management;

-- 1. Members Table (One-to-Many with Borrowing Records)
CREATE TABLE members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(15),
    address TEXT,
    membership_date DATE NOT NULL,
    membership_status ENUM('Active', 'Inactive', 'Suspended') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Authors Table (Many-to-Many with Books through book_authors)
CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    nationality VARCHAR(50),
    birth_year INT,
    biography TEXT,
    CONSTRAINT chk_birth_year CHECK (birth_year > 1500 AND birth_year < YEAR(CURRENT_DATE))
);

-- 3. Publishers Table (One-to-Many with Books)
CREATE TABLE publishers (
    publisher_id INT AUTO_INCREMENT PRIMARY KEY,
    publisher_name VARCHAR(100) UNIQUE NOT NULL,
    address TEXT,
    contact_email VARCHAR(100),
    contact_phone VARCHAR(15)
);

-- 4. Books Table (Central entity with multiple relationships)
CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    isbn VARCHAR(13) UNIQUE NOT NULL,
    title VARCHAR(255) NOT NULL,
    publication_year INT,
    genre VARCHAR(50),
    edition VARCHAR(20),
    publisher_id INT,
    total_copies INT NOT NULL DEFAULT 1,
    available_copies INT NOT NULL DEFAULT 1,
    shelf_location VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_publication_year CHECK (publication_year > 1500 AND publication_year <= YEAR(CURRENT_DATE)),
    CONSTRAINT chk_copies CHECK (available_copies <= total_copies AND available_copies >= 0),
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id) ON DELETE SET NULL
);

-- 5. Book-Authors Junction Table (Many-to-Many relationship)
CREATE TABLE book_authors (
    book_id INT,
    author_id INT,
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE CASCADE
);

-- 6. Borrowing Records Table (Many-to-Many between Members and Books)
CREATE TABLE borrowing_records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    late_fee DECIMAL(8,2) DEFAULT 0.00,
    status ENUM('Borrowed', 'Returned', 'Overdue') DEFAULT 'Borrowed',
    CONSTRAINT chk_dates CHECK (due_date >= borrow_date AND (return_date IS NULL OR return_date >= borrow_date)),
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE
);

-- 7. Fines Table (One-to-One with Borrowing Records)
CREATE TABLE fines (
    fine_id INT AUTO_INCREMENT PRIMARY KEY,
    record_id INT UNIQUE NOT NULL,
    member_id INT NOT NULL,
    amount DECIMAL(8,2) NOT NULL,
    issue_date DATE NOT NULL,
    paid_date DATE,
    payment_method ENUM('Cash', 'Card', 'Online') DEFAULT 'Cash',
    status ENUM('Pending', 'Paid', 'Waived') DEFAULT 'Pending',
    FOREIGN KEY (record_id) REFERENCES borrowing_records(record_id) ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE
);

-- 8. Staff Table (Library employees)
CREATE TABLE staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(15),
    position VARCHAR(50) NOT NULL,
    hire_date DATE NOT NULL,
    salary DECIMAL(10,2),
    department VARCHAR(50),
    CONSTRAINT chk_salary CHECK (salary > 0)
);

-- 9. Reservations Table (Members can reserve books)
CREATE TABLE reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    reservation_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pending', 'Ready', 'Cancelled') DEFAULT 'Pending',
    expiry_date DATE,
    notes TEXT,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE
);

-- Insert sample data to demonstrate functionality
INSERT INTO publishers (publisher_name, address, contact_email, contact_phone) VALUES
('Penguin Random House', 'New York, USA', 'contact@penguin.com', '+1-555-0101'),
('HarperCollins', 'London, UK', 'info@harpercollins.co.uk', '+44-20-7946-0958'),
('Simon & Schuster', 'New York, USA', 'support@simonschuster.com', '+1-555-0102');

INSERT INTO authors (first_name, last_name, nationality, birth_year) VALUES
('George', 'Orwell', 'British', 1903),
('J.K.', 'Rowling', 'British', 1965),
('Stephen', 'King', 'American', 1947),
('Agatha', 'Christie', 'British', 1890);

INSERT INTO books (isbn, title, publication_year, genre, edition, publisher_id, total_copies, available_copies, shelf_location) VALUES
('9780451524935', '1984', 1949, 'Dystopian', '1st', 1, 5, 5, 'A101'),
('9780439554930', 'Harry Potter and the Sorcerer''s Stone', 1997, 'Fantasy', '1st', 2, 3, 3, 'B205'),
('9781501142970', 'The Shining', 1977, 'Horror', '2nd', 3, 4, 4, 'C304'),
('9780062073501', 'Murder on the Orient Express', 1934, 'Mystery', '3rd', 2, 2, 2, 'D412');

INSERT INTO book_authors (book_id, author_id) VALUES
(1, 1),  -- 1984 by George Orwell
(2, 2),  -- Harry Potter by J.K. Rowling
(3, 3),  -- The Shining by Stephen King
(4, 4);  -- Murder on the Orient Express by Agatha Christie

INSERT INTO members (first_name, last_name, email, phone, address, membership_date, membership_status) VALUES
('John', 'Doe', 'john.doe@email.com', '555-0101', '123 Main St, Cityville', '2024-01-15', 'Active'),
('Jane', 'Smith', 'jane.smith@email.com', '555-0102', '456 Oak Ave, Townsville', '2024-02-20', 'Active'),
('Bob', 'Johnson', 'bob.johnson@email.com', '555-0103', '789 Pine Rd, Villagetown', '2024-03-10', 'Active');

INSERT INTO staff (first_name, last_name, email, phone, position, hire_date, salary, department) VALUES
('Alice', 'Brown', 'alice.brown@library.org', '555-0201', 'Librarian', '2020-05-15', 55000.00, 'Public Services'),
('David', 'Wilson', 'david.wilson@library.org', '555-0202', 'Library Assistant', '2022-08-10', 35000.00, 'Circulation');

-- Create indexes for better performance
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_genre ON books(genre);
CREATE INDEX idx_members_email ON members(email);
CREATE INDEX idx_borrowing_member ON borrowing_records(member_id);
CREATE INDEX idx_borrowing_book ON borrowing_records(book_id);
CREATE INDEX idx_borrowing_dates ON borrowing_records(borrow_date, due_date);

-- Create a view for currently borrowed books
CREATE VIEW currently_borrowed_books AS
SELECT 
    m.first_name, 
    m.last_name, 
    b.title, 
    br.borrow_date, 
    br.due_date,
    DATEDIFF(CURRENT_DATE, br.due_date) AS days_overdue
FROM borrowing_records br
JOIN members m ON br.member_id = m.member_id
JOIN books b ON br.book_id = b.book_id
WHERE br.return_date IS NULL;

-- Create a view for book availability
CREATE VIEW book_availability AS
SELECT 
    b.book_id,
    b.title,
    b.available_copies,
    b.total_copies,
    CASE 
        WHEN b.available_copies > 0 THEN 'Available'
        ELSE 'Checked Out'
    END AS availability_status
FROM books b;

-- Display success message
SELECT 'Library Management System database created successfully!' AS message;