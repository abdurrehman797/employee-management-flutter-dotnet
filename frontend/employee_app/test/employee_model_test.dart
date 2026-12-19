import 'package:employee_app/data/models/employee.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Employee.fromJson reads the API field names', () {
    final employee = Employee.fromJson({
      'id': 7,
      'name': 'Sara Ahmed',
      'position': 'Project Manager',
    });

    expect(employee.id, 7);
    expect(employee.name, 'Sara Ahmed');
    expect(employee.position, 'Project Manager');
  });

  test('Employee.toJson writes the API field names', () {
    const employee = Employee(id: 3, name: 'Usman Tariq', position: 'QA Analyst');

    expect(employee.toJson(), {
      'id': 3,
      'name': 'Usman Tariq',
      'position': 'QA Analyst',
    });
  });
}