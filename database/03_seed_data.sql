USE EmployeeDB;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Employees)
BEGIN
    INSERT INTO dbo.Employees (Name, Position)
    VALUES (N'Ali Khan', N'Software Engineer'),
           (N'Sara Ahmed', N'Project Manager'),
           (N'Usman Tariq', N'QA Analyst');
END
GO