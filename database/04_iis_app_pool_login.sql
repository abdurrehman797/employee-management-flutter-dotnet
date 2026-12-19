USE master;
GO

IF SUSER_ID(N'IIS APPPOOL\EmployeeApi') IS NULL
    CREATE LOGIN [IIS APPPOOL\EmployeeApi] FROM WINDOWS;
GO

USE EmployeeDB;
GO

IF USER_ID(N'IIS APPPOOL\EmployeeApi') IS NULL
    CREATE USER [IIS APPPOOL\EmployeeApi] FOR LOGIN [IIS APPPOOL\EmployeeApi];
GO

-- The API only calls stored procedures, so EXECUTE is all it needs
GRANT EXECUTE ON SCHEMA::dbo TO [IIS APPPOOL\EmployeeApi];
GO