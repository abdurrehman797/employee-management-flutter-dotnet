import 'package:flutter/foundation.dart';

import '../data/employee_api_service.dart';
import '../data/models/employee.dart';

class EmployeeController extends ChangeNotifier {
  final EmployeeApiService _api;

  EmployeeController({EmployeeApiService? api})
      : _api = api ?? EmployeeApiService();

  List<Employee> _employees = [];
  bool _isLoading = false;
  String? _error;
  String _query = '';

  List<Employee> get employees => List.unmodifiable(_employees);
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Employee> get filteredEmployees {
  final q = _query.trim().toLowerCase();
  if (q.isEmpty) return employees;
  return _employees
      .where((e) =>
          e.name.toLowerCase().contains(q) ||
          e.position.toLowerCase().contains(q))
      .toList();
  }

  void setSearchQuery(String query) {
    _query = query;
    notifyListeners();
  }

  Future<void> loadEmployees() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _employees = await _api.getEmployees();
    } on ApiException catch (e) {
      _error = e.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addEmployee(String name, String position) {
    return _runAndReload(name, position, () async {
      await _api.addEmployee(
        Employee(id: 0, name: name.trim(), position: position.trim()),
      );
    });
  }

  Future<bool> updateEmployee(int id, String name, String position) {
    return _runAndReload(name, position, () async {
      await _api.updateEmployee(
        Employee(id: id, name: name.trim(), position: position.trim()),
      );
    });
  }

  Future<bool> deleteEmployee(int id) async {
    try {
      await _api.deleteEmployee(id);
      await loadEmployees();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> _runAndReload(
    String name,
    String position,
    Future<void> Function() action,
  ) async {
    if (name.trim().isEmpty || position.trim().isEmpty) {
      _error = 'Name and position are required.';
      notifyListeners();
      return false;
    }

    try {
      await action();
      await loadEmployees();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }
}