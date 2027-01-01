USE employees;

-- Departments Table
drop table Departments;
CREATE TABLE Departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100)
);

-- Location Table

CREATE TABLE Location (
    location_id INT PRIMARY KEY,
    location VARCHAR(30)
);

-- Employees Table

CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(50),
    gender ENUM('M', 'F'),
    age INT,
    hire_date DATE,
    designation VARCHAR(100),
    department_id INT,
    location_id INT,
    salary DECIMAL(10,2),

    FOREIGN KEY (department_id)
        REFERENCES Departments(department_id),

    FOREIGN KEY (location_id)
        REFERENCES Location(location_id)
);

-- Table Alteration (ALTER)

-- A. Add a new column named email
ALTER TABLE Employees
ADD email VARCHAR(100);

-- B. Modify the designation column
ALTER TABLE Employees
MODIFY designation VARCHAR(150);

-- C. Drop the age column
ALTER TABLE Employees
DROP COLUMN age;

-- D. Rename hire_date to date_of_joining
ALTER TABLE Employees
RENAME COLUMN hire_date TO date_of_joining;

--  Table Renaming (RENAME)

-- A. Rename Departments to Departments_Info
RENAME TABLE Departments TO Departments_Info;

-- B. Rename Location to Locations
RENAME TABLE Location TO Locations;

-- 4. Table Truncation (TRUNCATE)

TRUNCATE TABLE Employees;

-- 5. Database and Table Dropping (DROP)

-- A. Drop the Employees table
DROP TABLE Employees;

-- B. Drop the employee database
DROP DATABASE employee;

-- Constraints
-- 1. Database Recreation
DROP DATABASE IF EXISTS employee;
CREATE DATABASE employee;
USE employee;

-- 2. Departments Table Constraints
CREATE TABLE Departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE
);

-- 3. Location Table Constraints
CREATE TABLE Location (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    location VARCHAR(30) NOT NULL UNIQUE
);

-- 4. Employees Table Constraints
CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(50) NOT NULL,
    gender ENUM('M', 'F'),
    age INT CHECK (age >= 18),
    hire_date DATE DEFAULT (CURRENT_DATE),
    designation VARCHAR(100),
    department_id INT,
    location_id INT,
    salary DECIMAL(10,2),

    FOREIGN KEY (department_id)
        REFERENCES Departments(department_id),

    FOREIGN KEY (location_id)
        REFERENCES Location(location_id)
);

-- Verify the Tables and Constraints
SHOW TABLES;
DESC Departments;
DESC Location;
DESC Employees;
SHOW CREATE TABLE Employees;

-- Test the Constraints
INSERT INTO Departments
VALUES
(1, 'Mathematics'),
(2, 'Science'),
(3, 'Computer Science');

INSERT INTO Location (location)
VALUES
('Kochi'),
('Alappuzha'),
('Kottayam');

INSERT INTO Employees
(employee_id, employee_name, gender, age, designation,
department_id, location_id, salary)
VALUES
(101, 'Anita', 'F', 28, 'Teacher', 1, 1, 35000.00),
(102, 'Rahul', 'M', 30, 'Manager', 2, 2, 45000.00),
(103, 'Arun', 'M', 25, 'Analyst', 3, 3, 30000.00);

USE employee;

-- Part A: Distinct Values
-- 1. Retrieve distinct salaries from the Employees table.

SELECT DISTINCT salary
FROM Employee;

-- Part B: Alias (AS)
-- 2. Provide aliases for age and salary columns as Employee_Age and Employee_Salary.

SELECT
    age AS Employee_Age,
    salary AS Employee_Salary
FROM Employee;

-- Part C: WHERE Clause & Operators
-- (a). Retrieve employees with a salary greater than ₹50,000 and hired before 2016-01-01

SELECT *
FROM Employee
WHERE salary > 50000
AND hire_date < '2016-01-01';

-- 3(b). Find the employee whose designation is missing and fill it with "Data Scientist".
UPDATE Employee
SET designation = 'Data Scientist'
WHERE designation IS NULL
   OR TRIM(designation) = '';
   
-- Part D: Sorting and Grouping Data
-- 4. ORDER BY
SELECT *
FROM Employees
ORDER BY department_id ASC, salary DESC;

-- 5. LIMIT
SELECT *
FROM Employees
WHERE YEAR(hire_date) = 2018
ORDER BY hire_date ASC
LIMIT 5;

-- 6. Aggregate Functions
-- 6(a). Calculate the sum of all salaries in the Finance department.

SELECT SUM(e.salary) AS Total_Finance_Salary
FROM Employees e
INNER JOIN Departments d
ON e.department_id = d.department_id
WHERE d.department_name = 'Finance';

-- 6(b). Find the minimum age among all employees.

SELECT MIN(age) AS Minimum_Age
FROM Employees;

-- 7. GROUP BY
-- 7(a). List the maximum salary for each location.

SELECT
    l.location,
    MAX(e.salary) AS Maximum_Salary
FROM Location l
INNER JOIN Employees e
ON l.location_id = e.location_id
GROUP BY l.location;

-- 7(b). Calculate the average salary for each designation containing the word 'Analyst'.
SELECT
    designation,
    AVG(salary) AS Average_Salary
FROM Employees
WHERE designation LIKE '%Analyst%'
GROUP BY designation;

-- 8. HAVING
-- 8(a). Find departments with less than 3 employees.

SELECT
    d.department_name,
    COUNT(e.employee_id) AS Total_Employees
FROM Departments d
LEFT JOIN Employees e
ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) < 3;

-- 8(b). Find locations with female employees whose average age is below 30.

SELECT
    l.location,
    AVG(e.age) AS Average_Age
FROM Location l
INNER JOIN Employees e
ON l.location_id = e.location_id
WHERE e.gender = 'F'
GROUP BY l.location_id, l.location
HAVING AVG(e.age) < 30;

-- 9. INNER JOIN

SELECT
    e.employee_name,
    e.designation,
    d.department_name
FROM Employees e
INNER JOIN Departments d
ON e.department_id = d.department_id;

-- 10. LEFT JOIN

SELECT
    d.department_name,
    COUNT(e.employee_id) AS Total_Employees
FROM Departments d
LEFT JOIN Employees e
ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;

-- 11. RIGHT JOIN

SELECT
    l.location,
    e.employee_name
FROM Employees e
RIGHT JOIN Location l
ON e.location_id = l.location_id;











