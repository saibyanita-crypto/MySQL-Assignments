USE employees;

-- Departments Table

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











