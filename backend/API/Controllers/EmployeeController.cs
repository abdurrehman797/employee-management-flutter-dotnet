using Microsoft.AspNetCore.Mvc;
using BLL;
using DAL.Models;

namespace API.Controllers;

[Route("api/[controller]")]
[ApiController]
public class EmployeeController : ControllerBase
{
    private readonly EmployeeService _employeeService;

    public EmployeeController(EmployeeService employeeService)
    {
        _employeeService = employeeService;
    }

    [HttpGet("getEmployee")]
    public IActionResult GetEmployees()
    {
        var employees = _employeeService.GetEmployeeList();
        return Ok(employees);
    }

    [HttpPost("addEmployee")]
    public IActionResult AddEmployee([FromBody] Employee employee)
    {
        try
        {
            var created = _employeeService.AddEmployee(employee);
            return Ok(created);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPut("updateEmployee/{id}")]
    public IActionResult UpdateEmployee(int id, [FromBody] Employee employee)
    {
        try
        {
            employee.Id = id;
            bool updated = _employeeService.UpdateEmployee(employee);
            return updated ? Ok(employee) : NotFound(new { message = "Employee not found." });
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpDelete("deleteEmployee/{id}")]
    public IActionResult DeleteEmployee(int id)
    {
        bool deleted = _employeeService.DeleteEmployee(id);
        return deleted ? NoContent() : NotFound(new { message = "Employee not found." });
    }
}