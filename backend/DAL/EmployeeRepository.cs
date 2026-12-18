using System.Data;
using Microsoft.Data.SqlClient;
using DAL.Models;

namespace DAL;

public class EmployeeRepository
{
    private readonly string _connectionString;

    public EmployeeRepository(string connectionString)
    {
        _connectionString = connectionString;
    }

    public List<Employee> GetEmployees()
    {
        var employees = new List<Employee>();

        using (SqlConnection conn = new SqlConnection(_connectionString))
        {
            SqlCommand cmd = new SqlCommand("GetEmployee", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            conn.Open();

            using (SqlDataReader reader = cmd.ExecuteReader())
            {
                while (reader.Read())
                {
                    employees.Add(new Employee
                    {
                        Id = reader.GetInt32(0),
                        Name = reader.GetString(1),
                        Position = reader.GetString(2),
                    });
                }
            }
        }

        return employees;
    }

    public int AddEmployee(Employee employee)
    {
        using (SqlConnection conn = new SqlConnection(_connectionString))
        {
            SqlCommand cmd = new SqlCommand("AddEmployee", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@Name", SqlDbType.NVarChar, 100).Value = employee.Name;
            cmd.Parameters.Add("@Position", SqlDbType.NVarChar, 100).Value = employee.Position;
            conn.Open();

            return Convert.ToInt32(cmd.ExecuteScalar());
        }
    }

    public bool UpdateEmployee(Employee employee)
    {
        using (SqlConnection conn = new SqlConnection(_connectionString))
        {
            SqlCommand cmd = new SqlCommand("UpdateEmployee", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@Id", SqlDbType.Int).Value = employee.Id;
            cmd.Parameters.Add("@Name", SqlDbType.NVarChar, 100).Value = employee.Name;
            cmd.Parameters.Add("@Position", SqlDbType.NVarChar, 100).Value = employee.Position;
            conn.Open();

            return cmd.ExecuteNonQuery() > 0;
        }
    }

    public bool DeleteEmployee(int id)
    {
        using (SqlConnection conn = new SqlConnection(_connectionString))
        {
            SqlCommand cmd = new SqlCommand("DeleteEmployee", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@Id", SqlDbType.Int).Value = id;
            conn.Open();

            return cmd.ExecuteNonQuery() > 0;
        }
    }
}