using BLL;
using DAL;

var builder = WebApplication.CreateBuilder(args);

var connectionString = builder.Configuration.GetConnectionString("DefaultConnection")
    ?? throw new InvalidOperationException("Connection string 'DefaultConnection' not found.");

builder.Services.AddControllers();
builder.Services.AddScoped(_ => new EmployeeRepository(connectionString));
builder.Services.AddScoped<EmployeeService>();

// Flutter web runs on a random localhost port during development
builder.Services.AddCors(options =>
{
    options.AddPolicy("FlutterWeb", policy =>
        policy.SetIsOriginAllowed(origin => new Uri(origin).Host == "localhost")
              .AllowAnyHeader()
              .AllowAnyMethod());
});

var app = builder.Build();

app.UseCors("FlutterWeb");
app.UseAuthorization();
app.MapControllers();

app.Run();