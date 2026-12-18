using DAL;
using DAL.Models;

namespace BLL;

public class EmployeeService
{
    private readonly EmployeeRepository _employeeRepo;

    public EmployeeService(EmployeeRepository employeeRepo)
    {
        _employeeRepo = employeeRepo;
    }

    public List<Employee> GetEmployeeList()
    {
        return _employeeRepo.GetEmployees();
    }

    public Employee AddEmployee(Employee employee)
    {
        Validate(employee);
        employee.Name = employee.Name.Trim();
        employee.Position = employee.Position.Trim();
        employee.Id = _employeeRepo.AddEmployee(employee);
        return employee;
    }

    public bool UpdateEmployee(Employee employee)
    {
        Validate(employee);
        employee.Name = employee.Name.Trim();
        employee.Position = employee.Position.Trim();
        return _employeeRepo.UpdateEmployee(employee);
    }

    public bool DeleteEmployee(int id)
    {
        return _employeeRepo.DeleteEmployee(id);
    }

    private static void Validate(Employee employee)
    {
        if (string.IsNullOrWhiteSpace(employee.Name))
            throw new ArgumentException("Employee name is required.");

        if (string.IsNullOrWhiteSpace(employee.Position))
            throw new ArgumentException("Employee position is required.");

        if (employee.Name.Trim().Length > 100 || employee.Position.Trim().Length > 100)
            throw new ArgumentException("Name and position must be 100 characters or fewer.");
    }
}