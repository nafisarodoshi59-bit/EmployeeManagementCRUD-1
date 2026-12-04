IF DB_ID(N'dbEmployeeDetails') IS NULL
    CREATE DATABASE dbEmployeeDetails;
GO
USE dbEmployeeDetails;
GO

IF OBJECT_ID(N'dbo.Departments', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Departments
    (
        DepartmentId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        DepartmentName NVARCHAR(50) NOT NULL UNIQUE
    );
END;
GO

IF OBJECT_ID(N'dbo.Emp_details', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Emp_details
    (
        EmpId NVARCHAR(20) NOT NULL PRIMARY KEY,
        EmpName NVARCHAR(100) NOT NULL,
        EmpAge INT NOT NULL CHECK (EmpAge BETWEEN 18 AND 70),
        EmpContact NVARCHAR(20) NOT NULL,
        EmpGender NVARCHAR(10) NOT NULL CHECK (EmpGender IN ('Male', 'Female', 'Other')),
        DepartmentId INT NOT NULL,
        CONSTRAINT FK_Emp_Department FOREIGN KEY (DepartmentId)
            REFERENCES dbo.Departments(DepartmentId)
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Departments)
BEGIN
    INSERT INTO dbo.Departments (DepartmentName)
    VALUES (N'HR'), (N'IT'), (N'Finance'), (N'Sales');
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Emp_details WHERE EmpId=N'E001')
    INSERT INTO dbo.Emp_details (EmpId, EmpName, EmpAge, EmpContact, EmpGender, DepartmentId)
    SELECT N'E001', N'Ayesha Rahman', 24, N'01710000001', N'Female', DepartmentId
    FROM dbo.Departments WHERE DepartmentName=N'HR';

IF NOT EXISTS (SELECT 1 FROM dbo.Emp_details WHERE EmpId=N'E002')
    INSERT INTO dbo.Emp_details (EmpId, EmpName, EmpAge, EmpContact, EmpGender, DepartmentId)
    SELECT N'E002', N'Tanvir Hasan', 27, N'01810000002', N'Male', DepartmentId
    FROM dbo.Departments WHERE DepartmentName=N'IT';

IF NOT EXISTS (SELECT 1 FROM dbo.Emp_details WHERE EmpId=N'E003')
    INSERT INTO dbo.Emp_details (EmpId, EmpName, EmpAge, EmpContact, EmpGender, DepartmentId)
    SELECT N'E003', N'Nabila Islam', 22, N'01910000003', N'Female', DepartmentId
    FROM dbo.Departments WHERE DepartmentName=N'Finance';
GO

SELECT e.EmpId, e.EmpName, e.EmpAge, e.EmpContact, e.EmpGender, d.DepartmentName
FROM dbo.Emp_details e
JOIN dbo.Departments d ON d.DepartmentId=e.DepartmentId
ORDER BY e.EmpId;


-- Application accounts for Login and Registration.
-- Passwords are stored as PBKDF2 hashes with a unique salt, never as plain text.
IF OBJECT_ID(N'dbo.AppUsers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.AppUsers
    (
        UserId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        Username NVARCHAR(50) NOT NULL UNIQUE,
        PasswordHash VARBINARY(32) NOT NULL,
        PasswordSalt VARBINARY(16) NOT NULL,
        CreatedAt DATETIME NOT NULL CONSTRAINT DF_AppUsers_CreatedAt DEFAULT(GETDATE())
    );
END;
GO
