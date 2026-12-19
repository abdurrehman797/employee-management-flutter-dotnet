import 'dart:convert';

import 'package:employee_app/business_logic/employee_controller.dart';
import 'package:employee_app/data/employee_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

EmployeeController buildController(MockClientHandler handler) {
  return EmployeeController(
    api: EmployeeApiService(client: MockClient(handler)),
  );
}

http.Response jsonResponse(Object body, int status) {
  return http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );
}

void main() {
  test('loadEmployees fills the list from the API', () async {
    final controller = buildController((request) async {
      return jsonResponse([
        {'id': 1, 'name': 'Ali Khan', 'position': 'Software Engineer'},
        {'id': 2, 'name': 'Sara Ahmed', 'position': 'Project Manager'},
      ], 200);
    });

    await controller.loadEmployees();

    expect(controller.employees.length, 2);
    expect(controller.employees.first.name, 'Ali Khan');
    expect(controller.error, isNull);
    expect(controller.isLoading, isFalse);
  });

  test('loadEmployees reports an error when the server is unreachable', () async {
    final controller = buildController((request) async {
      throw Exception('connection refused');
    });

    await controller.loadEmployees();

    expect(controller.employees, isEmpty);
    expect(controller.error, 'Cannot reach the server. Is the API running?');
  });

  test('addEmployee with an empty name fails without calling the API', () async {
    var requestCount = 0;
    final controller = buildController((request) async {
      requestCount++;
      return jsonResponse([], 200);
    });

    final ok = await controller.addEmployee('   ', 'Intern');

    expect(ok, isFalse);
    expect(requestCount, 0);
    expect(controller.error, 'Name and position are required.');
  });

  test('addEmployee shows the message sent back by the server', () async {
    final controller = buildController((request) async {
      return jsonResponse({'message': 'Employee name is required.'}, 400);
    });

    final ok = await controller.addEmployee('x', 'y');

    expect(ok, isFalse);
    expect(controller.error, 'Employee name is required.');
  });

  test('deleteEmployee calls DELETE and then reloads the list', () async {
    final methods = <String>[];
    final controller = buildController((request) async {
      methods.add(request.method);
      if (request.method == 'DELETE') {
        return http.Response('', 204);
      }
      return jsonResponse([], 200);
    });

    final ok = await controller.deleteEmployee(5);

    expect(ok, isTrue);
    expect(methods, ['DELETE', 'GET']);
  });
}