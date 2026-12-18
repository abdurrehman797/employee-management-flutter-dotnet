import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'models/employee.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class EmployeeApiService {
  final http.Client _client;

  EmployeeApiService({http.Client? client}) : _client = client ?? http.Client();

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
  };

  Future<List<Employee>> getEmployees() async {
    final response = await _send(
      () => _client.get(Uri.parse('${ApiConfig.baseUrl}/getEmployee')),
    );
    final List<dynamic> data = jsonDecode(response.body);
    return data
        .map((item) => Employee.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Employee> addEmployee(Employee employee) async {
    final response = await _send(
      () => _client.post(
        Uri.parse('${ApiConfig.baseUrl}/addEmployee'),
        headers: _headers,
        body: jsonEncode(employee.toJson()),
      ),
    );
    return Employee.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> updateEmployee(Employee employee) async {
    await _send(
      () => _client.put(
        Uri.parse('${ApiConfig.baseUrl}/updateEmployee/${employee.id}'),
        headers: _headers,
        body: jsonEncode(employee.toJson()),
      ),
    );
  }

  Future<void> deleteEmployee(int id) async {
    await _send(
      () => _client.delete(Uri.parse('${ApiConfig.baseUrl}/deleteEmployee/$id')),
    );
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request();
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response;
      }
      throw ApiException(_extractMessage(response));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Cannot reach the server. Is the API running?');
    }
  }

  String _extractMessage(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic> && body['message'] is String) {
        return body['message'] as String;
      }
    } catch (_) {}
    return 'Request failed (${response.statusCode}).';
  }
}