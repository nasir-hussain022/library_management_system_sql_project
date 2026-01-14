/* Project:
  Library Management System*/

SELECT 
    *
FROM
    books;
    
    
SELECT 
    *
FROM
    branch;
    
    
SELECT 
    *
FROM
    employees;
    
    
SELECT 
    *
FROM
    issued_status;
    
    
SELECT 
    *
FROM
    members;
    
    
SELECT 
    *
FROM
    return_status;
    

-- Task 1. Insert New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"
INSERT INTO books (isbn, book_title, category, rental_price, status, author, publisher)
         values('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');
SELECT 
    COUNT(*)
FROM
    books;
         
-- Task 2: Update an Existing Member's Address
SELECT 
    *
FROM
    members;
         
UPDATE members 
SET 
    member_address = '45 Main st'
WHERE
    member_id = 'C101';
         
         
-- Task 3: Delete a Record from the Issued Status Table 
-- Objective: Delete the record with issued_id = 'IS121' from the issued_status table.         

SELECT 
    *
FROM
    issued_status
WHERE
    issued_id = 'IS121';

DELETE FROM issued_status 
WHERE
    issued_id = 'IS121';


-- Task 4: Retrieve issued_book_name, issused_date, issued_emp_id, rental_price
SELECT 
    issued_book_name, issused_date, issued_emp_id, rental_price
FROM
    (SELECT 
        *
    FROM
        books AS b
    INNER JOIN issued_status AS ist ON b.isbn = ist.issued_book_isbn
    WHERE
        issued_emp_id = 'E101');
 
 -- Task 5: List Members Who Have Issued More Than One Book 

 SELECT m.member_name, count(issued_id)  from members m
 INNER JOIN issued_status ist
 on m.member_id = ist.issued_member_id
 group by 1
 having count(issued_id) > 1
 
 
-- Task 6: Create Summary Tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt

CREATE TABLE book_counts as
SELECT book_title, count(issued_id) as issued_book_count from books as b
inner join issued_status as ist
on b.isbn = ist.issued_book_isbn
group by 1;


-- Task 7. Retrieve All Books in a Specific Category:

SELECT 
    *
FROM
    books
WHERE
    category = 'fiction';


-- Task 8: Find Total Rental Income by Category:
SELECT 
    category, SUM(rental_price) AS rental_income
FROM
    books
GROUP BY 1;

-- Task 9: List Members Who Registered in the Last 180 Days:

INSERT INTO members(member_id, member_name, member_address, reg_date)
VALUES
('C122', 'sam', '145 Main St', '2025-12-01'),
('C123', 'john', '133 Main St', '2026-01-01');

SELECT 
    *
FROM
    members
WHERE
    reg_date >= DATE_SUB(CURRENT_DATE, INTERVAL 180 DAY);



-- task 10 List Employees with Their Branch Manager's Name and their branch details:

SELECT 
    e.*, manager_id, e2.emp_name AS manager_name
FROM
    branch b
        INNER JOIN
    employees e ON b.branch_id = e.branch_id
        JOIN
    employees e2 ON b.manager_id = e2.emp_id;


-- Task 11. Create a Table of Books with Rental Price Above a Certain Threshold 7USD:

CREATE TABLE books_price_greater_than_seven AS SELECT * FROM
    Books
WHERE
    rental_price > 7;


SELECT 
    *
FROM
    books_price_greater_than_seven;


-- Task 12: Retrieve the List of Books Not Yet Returned

SELECT 
    book_title
FROM
    books b
        INNER JOIN
    issued_status ist ON b.isbn = ist.issued_book_isbn
        LEFT JOIN
    return_status rs ON rs.issued_id = ist.issued_id
WHERE
    rs.return_id IS NULL
        AND ist.issued_id IS NOT NULL;



/*
Task 13:
Write a query to identify members who have overdue books (assume a 20-day return period). 
Display the member's_id, member's name, book title, issue date, and days overdue.
*/

SELECT 
    member_id,
    member_name,
    book_title,
    issued_date,
    DATEDIFF(CURRENT_DATE, issued_date) AS days_overdue
FROM
    books b
        INNER JOIN
    issued_status ist ON b.isbn = ist.issued_book_isbn
        INNER JOIN
    return_status rs ON rs.issued_id = ist.issued_id
        INNER JOIN
    members m ON m.member_id = ist.issued_member_id
WHERE
    DATEDIFF(CURRENT_DATE, issued_date) > 20;
                      -- or
-- WHERE issued_date < DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY);


CREATE TABLE branch_reports AS SELECT b.branch_id,
    b.manager_id,
    COUNT(ist.issued_id) AS number_book_issued,
    COUNT(rs.return_id) AS number_of_book_return,
    SUM(bk.rental_price) AS total_revenue FROM
    issued_status AS ist
        JOIN
    employees AS e ON e.emp_id = ist.issued_emp_id
        JOIN
    branch AS b ON e.branch_id = b.branch_id
        LEFT JOIN
    return_status AS rs ON rs.issued_id = ist.issued_id
        JOIN
    books AS bk ON ist.issued_book_isbn = bk.isbn
GROUP BY 1 , 2;

SELECT 
    *
FROM
    branch_reports;



-- Task 15: 
-- Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued at least one book in the last 2 months.

CREATE TABLE active_members AS SELECT * FROM
    members
WHERE
    member_id IN (SELECT DISTINCT
            issued_member_id
        FROM
            issued_status
        WHERE
            issued_date >= DATE_SUB(CURRENT_DATE, INTERVAL 2 YEAR))
;


SELECT 
    *
FROM
    active_members;



-- Task 16: Find Employees with the Most Book Issues Processed
-- Write a query to find the top 3 employees who have processed the most book issues. Display the employee name, number of books processed, and their branch.

SELECT 
    e.emp_name, b.*, COUNT(ist.issued_id) AS no_book_issued
FROM
    issued_status AS ist
        JOIN
    employees AS e ON e.emp_id = ist.issued_emp_id
        JOIN
    branch AS b ON e.branch_id = b.branch_id
GROUP BY 1 , 2
ORDER BY no_book_issued DESC
LIMIT 3;





 
 
 
