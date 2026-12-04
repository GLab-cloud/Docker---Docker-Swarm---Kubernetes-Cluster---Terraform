-- =========================================================================
-- LAB D13: INSTALL AND MANAGE MS SQL SERVER ON DOCKER 
-- =========================================================================

-- STEP 1: CHECK SYSTEM DATABASES
-- Query sysdatabases in master to list all existing databases
SELECT name FROM master.dbo.sysdatabases;
GO -- End the batch and send commands to SQL Server for execution


-- STEP 2: CREATE AND SELECT THE WORKING DATABASE
-- Check if database 'abc' does not exist before creating it
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'abc1')
BEGIN
    CREATE DATABASE abc1; -- Create a new database named 'abc'
END
GO

-- Switch the current database context to 'abc1'
USE abc1;
GO


-- STEP 3: CREATE THE 'student' TABLE
-- Drop the 'student' table if it already exists to prevent errors on re-runs
IF OBJECT_ID('student', 'U') IS NOT NULL
    DROP TABLE student; -- Drop existing student table
GO

-- Initialize the 'student' table structure with 3 columns
CREATE TABLE student (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY, -- Auto-incrementing primary key starting at 1, step 1
    fullname NVARCHAR(50),                     -- Student full name (NVARCHAR supports Unicode characters)
    age INT NOT NULL                           -- Student age (integer, required field)
);
GO


-- STEP 4: VERIFY CREATED TABLES
-- List all user-defined tables inside database 'abc'
SELECT name FROM sys.tables;
GO


-- STEP 5: INSERT SAMPLE DATA (INSERT)
-- Omit 'id' column as SQL Server generates values automatically
-- The 'N' prefix ensures proper Unicode string storage
INSERT INTO student (fullname, age) VALUES (N'NGUYEN VAN A', 20);
INSERT INTO student (fullname, age) VALUES (N'NGUYEN VAN B', 21);
INSERT INTO student (fullname, age) VALUES (N'NGUYEN VAN C', 22);
GO


-- STEP 6: QUERY INITIAL DATA (SELECT)
-- Retrieve all columns (*) and rows from the 'student' table
SELECT * FROM student;
GO


-- STEP 7: UPDATE AND DELETE RECORDS (UPDATE & DELETE)
-- Update the age of the student with id = 1 to 25
UPDATE student SET age = 25 WHERE id = 1;

-- Delete the record of the student with id = 3
DELETE FROM student WHERE id = 3;
GO


-- STEP 8: VERIFY FINAL RESULTS
-- Display remaining records in the 'student' table after update and delete
SELECT * FROM student;
GO

-- =========================================================================
-- END OF TEST.SQL SCRIPT
-- =========================================================================
