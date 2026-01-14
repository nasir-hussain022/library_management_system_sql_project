# Library Management System SQL Project

## Project Overview

**Project Title**: Library Management System  
**Database**: `library_management`

This project implements a comprehensive Library Management System using SQL to automate the tracking of books, members, and transactions. It utilizes advanced querying techniques—including multi-table joins, CTAS for reporting, and date-based logic—to manage library operations, track overdue items, and generate real-time performance insights for branch managers.

![Library_project](library_image.png)

## Objectives

1. **Core Data Management**: Establish a robust database structure to manage information across books, library branches, employees, and members, ensuring seamless CRUD (Create, Read, Update, Delete) operations.
2. **Operational Reporting**: Develop advanced SQL queries to generate high-level business insights, such as total rental income by category and branch-specific performance reports.
3. **Workflow Optimization**:Use CTAS (Create Table As Select) to generate dynamic summary tables (like book_counts or branch_reports), making it easier for administrators to access processed data without running complex joins repeatedly.
4. **Advanced SQL Queries**: Develop complex queries to analyze and retrieve specific data.

## Project Structure

### 1. Database Setup
![ERD](library_ER_diagram.png)

- **Database Creation**: Created a database named `library_management`.
- **Table Creation**: Created tables for branches, employees, members, books, issued status, and return status. Each table includes relevant columns and relationships.

```sql
CREATE DATABASE library_management;

-- Create table 1 named branch

CREATE TABLE branch (
branch_id VARCHAR(5) PRIMARY KEY,
manager_id VARCHAR(5),
branch_address VARCHAR(12),
contact_no VARCHAR(12)
)

select * from books;

-- Create table 2 named employees

CREATE TABLE employees (
emp_id VARCHAR(5) PRIMARY KEY,
emp_name VARCHAR(20),	
position VARCHAR(15),	
salary int,
branch_id VARCHAR(15)
);

-- Create table 3 named books

CREATE TABLE books (
isbn VARCHAR(20) ,
book_title VARCHAR(100),
category VARCHAR(20),
rental_price float,
status VARCHAR(15),
author VARCHAR(50),
publisher VARCHAR(50)
);

-- I frogot to add a constraint in isbn column while creting the table which is present in the books table.
alter table books
modify isbn VARCHAR(20) PRIMARY KEY;

-- Create table 4 named members

CREATE  TABLE members (
member_id VARCHAR(20) PRIMARY KEY,
member_name VARCHAR(25),
member_address VARCHAR(80),	
reg_date DATE

);

-- Create table 5 named "IssueStatus"

CREATE TABLE issued_status
(
            issued_id VARCHAR(10) PRIMARY KEY,
            issued_member_id VARCHAR(30),
            issued_book_name VARCHAR(80),
            issued_date DATE,
            issued_book_isbn VARCHAR(50),
            issued_emp_id VARCHAR(10)
            );



-- Create table 5 named "ReturnStatus"
CREATE TABLE return_status
(
            return_id VARCHAR(10) PRIMARY KEY,
            issued_id VARCHAR(30),
            return_book_name VARCHAR(80),
            return_date DATE,
            return_book_isbn VARCHAR(50),
            FOREIGN KEY (return_book_isbn) REFERENCES books(isbn)
);

-- ADD FOREIGN KEY
-- I added foreign key after the creation of the tables, it can also be added while creating the table.
ALTER TABLE issued_status
ADD constraint FK_members 
foreign key (issued_member_id)
references members (member_id);


ALTER TABLE issued_status
ADD constraint FK_books 
foreign key (issued_book_isbn)
references books (isbn);

ALTER TABLE issued_status
ADD constraint FK_employees 
foreign key (issued_emp_id)
references employees (emp_id);

ALTER TABLE employees
ADD constraint FK_branch 
foreign key (branch_id)
references branch (branch_id);

ALTER TABLE return_status
ADD constraint FK_issued_status 
foreign key (issued_id)
references issued_status(issued_id);

ALTER TABLE return_status
ADD constraint FK_issued_status 
foreign key (issued_id)
references issued_status(issued_id);

```

### 2. CRUD Operations

- **Create**: Inserted sample records into the `books` table.
- **Read**: Retrieved and displayed data from various tables.
- **Update**: Updated records in the `employees` table.
- **Delete**: Removed records from the `members` table as needed.

**Task 1. Insert New Book Record**
-- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"

```sql
INSERT INTO books (isbn, book_title, category, rental_price, status, author, publisher)
         values('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');
SELECT 
    COUNT(*)
FROM
    books;
         
```
**Task 2: Update an Existing Member's Address**

```sql
SELECT 
    *
FROM
    members;
         
UPDATE members 
SET 
    member_address = '45 Main st'
WHERE
    member_id = 'C101';
```

**Task 3: Delete a Record from the Issued Status Table**
-- Objective: Delete the record with issued_id = 'IS121' from the issued_status table.         
```sql
DELETE FROM issued_status
WHERE   issued_id =   'IS121';
```

**Task 4: Retrieve issued_book_name, issused_date, issued_emp_id, rental_price**
```sql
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
```


**Task 5: List Members Who Have Issued More Than One Book**
```sql
SELECT
    issued_emp_id,
    COUNT(*)
FROM issued_status
GROUP BY 1
HAVING COUNT(*) > 1
```

- **Task 6: Create Summary Tables**: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**

```sql
CREATE TABLE book_counts as
SELECT book_title, count(issued_id) as issued_book_count from books as b
inner join issued_status as ist
on b.isbn = ist.issued_book_isbn
group by 1;
```


### 4. Data Analysis & Findings

Task 7. **Retrieve All Books in a Specific Category**:

```sql
SELECT 
    *
FROM
    books
WHERE
    category = 'fiction';
```

8. **Task 8: Find Total Rental Income by Category**:

```sql
SELECT 
    category, SUM(rental_price) AS rental_income
FROM
    books
GROUP BY 1;
```

9. **List Members Who Registered in the Last 180 Days**:
```sql

SELECT 
    *
FROM
    members
WHERE
    reg_date >= DATE_SUB(CURRENT_DATE, INTERVAL 180 DAY);

```

10. **List Employees with Their Branch Manager's Name and their branch details**:

```sql
SELECT 
    e.*, manager_id, e2.emp_name AS manager_name
FROM
    branch b
        INNER JOIN
    employees e ON b.branch_id = e.branch_id
        JOIN
    employees e2 ON b.manager_id = e2.emp_id;

```

Task 11. **Create a Table of Books with Rental Price Above a Certain Threshold**:
```sql
CREATE TABLE books_price_greater_than_seven AS SELECT * FROM
    Books
WHERE
    rental_price > 7;


SELECT 
    *
FROM
    books_price_greater_than_seven;

```

Task 12: **Retrieve the List of Books Not Yet Returned**
```sql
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

```

**Task 13:Write a query to identify members who have overdue books (assume a 20-day return period). 
Display the member's_id, member's name, book title, issue date, and days overdue.**  

```sql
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
-- WHERE issued_date < DATE_SUB(CURRENT_DATE, INTERVAL 20 DAY);


```


**Task 14: Branch Performance Report**  
Create a query that generates a performance report for each branch, showing the number of books issued, the number of books returned, and the total revenue generated from book rentals.

```sql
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
```

**Task 15: Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued at least one book in the last 2 months.**  

```sql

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


```


**Task 16: Write a query to find the top 3 employees who have processed the most book issues. Display the employee name, number of books processed, and their branch.**  

```sql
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


```


## Conclusion

This project showcases a complete Library Management System built with SQL, designed to automate everything from book tracking to member activity. By leveraging complex joins, aggregate functions, and automated reporting tables, the system transforms raw data into actionable insights—such as identifying overdue books and calculating branch revenue—demonstrating a professional-grade approach to database design and lifecycle management.

- **Instagram**: [Follow me on instagram for daily tips](https://www.instagram.com/bca_wale022/)
- **LinkedIn**: [Connect with me on linkedIn](https://www.linkedin.com/in/nasir-hussain022)
- **Contact**: [Send me an email](mailto:nasirhussainnk172@gmail.com)
