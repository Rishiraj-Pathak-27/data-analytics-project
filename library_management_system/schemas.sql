CREATE DATABASE IF NOT EXISTS library_management_system;
USE library_management_system;

-- Library Management System Project


# Schema Design

-- branch table
CREATE TABLE branch
(
branch_id VARCHAR(10) PRIMARY KEY,
manager_id VARCHAR(10),
branch_address VARCHAR(100),
contact_no VARCHAR(10)
)ENGINE=InnoDB;

ALTER TABLE branch
MODIFY contact_no VARCHAR(20);

-- CREATE INDEX idx_branch_id
-- ON branch(branch_id);

-- SHOW INDEX FROM branch;

-- DROP INDEX idx_branch_id ON branch;

-- employees table
CREATE TABLE employees
(
emp_id VARCHAR(10) PRIMARY KEY,
emp_name VARCHAR(30),
position VARCHAR(30),
salary INT,
branch_id VARCHAR(10)	-- FK
)ENGINE=InnoDB;

-- books table
CREATE TABLE books
(
isbn VARCHAR(20) PRIMARY KEY,
book_title VARCHAR(100),
category VARCHAR(20),
rental_price FLOAT,
status VARCHAR(5),
author VARCHAR(35),
publisher VARCHAR(55)
)ENGINE=InnoDB;

-- members table
CREATE TABLE members
(
member_id VARCHAR(10) PRIMARY KEY,
member_name VARCHAR(20),
member_address VARCHAR(70),
reg_date DATE
)ENGINE=InnoDB;

-- issued_status table
CREATE TABLE issued_status
(
issued_id VARCHAR(10) PRIMARY KEY,
issued_member_id VARCHAR(10), -- FK
issued_book_name VARCHAR(75), 
issued_date	DATE,  
issued_book_isbn VARCHAR(20),  -- FK
issued_emp_id VARCHAR(10)	-- FK
)ENGINE=InnoDB;

-- return_status table
CREATE TABLE return_status
(
return_id VARCHAR(10) PRIMARY KEY,
issued_id VARCHAR(10),	-- FK
return_book_name VARCHAR(75),
return_date	DATE,
return_book_isbn VARCHAR(20)	-- FK
)ENGINE=InnoDB;

-- Foreign Key & Data Modelling

ALTER TABLE issued_status
ADD CONSTRAINT fk_members
FOREIGN KEY (issued_member_id) REFERENCES members(member_id);

ALTER TABLE issued_status
ADD CONSTRAINT fk_issued_book_isbn
FOREIGN KEY (issued_book_isbn) REFERENCES books(isbn);

ALTER TABLE issued_status
ADD CONSTRAINT fk_emps
FOREIGN KEY (issued_emp_id) REFERENCES employees(emp_id);

ALTER TABLE employees
ADD CONSTRAINT fk_branch
FOREIGN KEY (branch_id) REFERENCES branch(branch_id);

ALTER TABLE return_status
ADD CONSTRAINT fk_issued_id
FOREIGN KEY (issued_id) REFERENCES issued_status(issued_id);

ALTER TABLE return_status
ADD CONSTRAINT fk_return_book_isbn
FOREIGN KEY (return_book_isbn) REFERENCES books(isbn);
