USE EmployeeDB;
GO

CREATE OR ALTER PROCEDURE dbo.GetEmployee
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Name, Position FROM dbo.Employees ORDER BY Id;
END
GO

CREATE OR ALTER PROCEDURE dbo.AddEmployee
    @Name     NVARCHAR(100),
    @Position NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Employees (Name, Position) VALUES (@Name, @Position);
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE OR ALTER PROCEDURE dbo.UpdateEmployee
    @Id       INT,
    @Name     NVARCHAR(100),
    @Position NVARCHAR(100)
AS
BEGIN
    UPDATE dbo.Employees SET Name = @Name, Position = @Position WHERE Id = @Id;
END
GO

CREATE OR ALTER PROCEDURE dbo.DeleteEmployee
    @Id INT
AS
BEGIN
    DELETE FROM dbo.Employees WHERE Id = @Id;
END
GO