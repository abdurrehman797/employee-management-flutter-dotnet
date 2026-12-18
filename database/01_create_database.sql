IF DB_ID('EmployeeDB') IS NULL
    CREATE DATABASE EmployeeDB;
GO

USE EmployeeDB;
GO

IF OBJECT_ID('dbo.Employees', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Employees
    (
        Id       INT IDENTITY(1,1) PRIMARY KEY,
        Name     NVARCHAR(100) NOT NULL,
        Position NVARCHAR(100) NOT NULL
    );
END
GO