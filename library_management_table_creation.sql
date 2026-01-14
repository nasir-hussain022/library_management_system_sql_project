
-- Library management system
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

