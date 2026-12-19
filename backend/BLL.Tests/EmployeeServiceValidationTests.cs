using DAL;
using DAL.Models;

namespace BLL.Tests;

public class EmployeeServiceValidationTests
{
    // The connection string is never used: validation fails before any database call.
    private static EmployeeService CreateService() =>
        new EmployeeService(new EmployeeRepository("Server=unused;Database=unused;"));

    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    public void AddEmployee_EmptyName_Throws(string name)
    {
        var service = CreateService();
        var employee = new Employee { Name = name, Position = "Developer" };

        var ex = Assert.Throws<ArgumentException>(() => service.AddEmployee(employee));

        Assert.Equal("Employee name is required.", ex.Message);
    }

    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    public void AddEmployee_EmptyPosition_Throws(string position)
    {
        var service = CreateService();
        var employee = new Employee { Name = "Ali Khan", Position = position };

        var ex = Assert.Throws<ArgumentException>(() => service.AddEmployee(employee));

        Assert.Equal("Employee position is required.", ex.Message);
    }

    [Fact]
    public void AddEmployee_NameLongerThan100_Throws()
    {
        var service = CreateService();
        var employee = new Employee { Name = new string('a', 101), Position = "Developer" };

        Assert.Throws<ArgumentException>(() => service.AddEmployee(employee));
    }

    [Fact]
    public void UpdateEmployee_EmptyName_Throws()
    {
        var service = CreateService();
        var employee = new Employee { Id = 1, Name = "", Position = "Developer" };

        Assert.Throws<ArgumentException>(() => service.UpdateEmployee(employee));
    }

    [Fact]
    public void UpdateEmployee_EmptyPosition_Throws()
    {
        var service = CreateService();
        var employee = new Employee { Id = 1, Name = "Ali Khan", Position = "" };

        Assert.Throws<ArgumentException>(() => service.UpdateEmployee(employee));
    }
}