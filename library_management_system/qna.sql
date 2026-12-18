# Data View and analysis

-- branch
SELECT *
FROM branch;

SELECT COUNT(*)
FROM branch;

-- employees
SELECT *
FROM employees;

SELECT COUNT(*)
FROM employees;

-- books
SELECT *
FROM books;

SELECT COUNT(*)
FROM books;

-- members
SELECT *
FROM members;

SELECT COUNT(*)
FROM members;

-- issued_status
SELECT *
FROM issued_status;

SELECT COUNT(*)
FROM issued_status;

-- return status
SELECT *
FROM return_status;

SELECT COUNT(*)
FROM return_status;

-- ---------------------------------------------------------------------------------

-- Project Tasks

# 1) Create a New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"

INSERT INTO books
VALUES
('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');

SELECT * FROM books;

# 2) Update an Existing Member's having id = C101 Address from '123 Main St' to '125 Main St'.

SELECT * FROM members;

SET SQL_SAFE_UPDATES = 0;

UPDATE members
SET member_address = '125 Main St'
WHERE member_id = 'C101';

SET SQL_SAFE_UPDATES = 1;

# 3) Delete a Record from the Issued Status Table
-- Objective: Delete the record with issued_id = 'IS121' from the issued_status table.

SELECT *
FROM issued_status;

DELETE FROM issued_status
WHERE issued_id = 'IS121';

# 4) Retrieve All Books Issued by a Specific Employee
-- Objective: Select all books issued by the employee with emp_id = 'E101'.

SELECT i.issued_book_name
FROM issued_status i
WHERE i.issued_emp_id = 'E101';

# 5) List Members Who Have Issued More Than One Book
-- Objective: Use GROUP BY to find members who have issued more than one book.

SELECT i.issued_member_id,
	   COUNT(*) AS total_books_issued
FROM issued_status i
GROUP BY i.issued_member_id
HAVING total_books_issued > 1;

# 6) CTAS (Create Table As Select)
-- Task 6: Create Summary Tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**

SELECT * FROM issued_status;
SELECT * FROM books;

CREATE TABLE book_issued_cnt 
AS 
(
SELECT b.isbn,
	   b.book_title,
       COUNT(i.issued_id) AS book_issued_cnt
FROM books b
JOIN issued_status i
ON b.isbn = i.issued_book_isbn
GROUP BY b.isbn, b.book_title
);

SELECT *
FROM book_issued_cnt;

# 7) Retrieve All Books in a Specific Category.

SELECT *
FROM books b
WHERE b.category="Classic";

# 8) Find Total Rental Income by Category.

SELECT * FROM books;

SELECT b.category,
	   SUM(b.rental_price) AS total_rental_income,
       COUNT(*)
FROM books b
JOIN issued_status i
ON b.isbn = i.issued_book_isbn
GROUP BY b.category;

# 9) List Members Who Registered in the Last 180 Days.

INSERT INTO members
VALUES
('C120','Rishiraj Pathak', '155 Indian St', '2026-06-21');

SELECT *
FROM members;

SELECT *
FROM members m
WHERE m.reg_date >= DATE_SUB(CURDATE(), INTERVAL 180 DAY);

# 10) List Employees with Their Branch Manager's Name and their branch details.

SELECT e.emp_id,
	   e.emp_name,
       e.position,
       e.salary,
       b.*,
       e2.emp_name AS manager_name
FROM employees e
JOIN branch b
ON e.branch_id = b.branch_id
JOIN employees e2
ON e2.emp_id = b.manager_id;

# 11) Create a Table of Books with Rental Price Above a Certain Threshold.

CREATE TABLE th_based_rental_price
AS
(SELECT *
FROM books b
WHERE b.rental_price > 7.00);

SELECT *
FROM th_based_rental_price;

# 12) Retrieve the List of Books Not Yet Returned.

SELECT i.issued_id
FROM issued_status i
LEFT JOIN return_status r
ON i.issued_id = r.issued_id
WHERE r.issued_id IS NULL;













