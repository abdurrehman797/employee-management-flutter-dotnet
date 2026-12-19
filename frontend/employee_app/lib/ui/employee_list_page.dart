import 'package:flutter/material.dart';

import '../business_logic/employee_controller.dart';
import '../data/models/employee.dart';
import 'employee_form_dialog.dart';

class EmployeeListPage extends StatefulWidget {
  const EmployeeListPage({super.key});

  @override
  State<EmployeeListPage> createState() => _EmployeeListPageState();
}

class _EmployeeListPageState extends State<EmployeeListPage> {
  final EmployeeController _controller = EmployeeController();

  @override
  void initState() {
    super.initState();
    _controller.loadEmployees();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _addEmployee() async {
    final result = await showEmployeeFormDialog(context);
    if (result == null || !mounted) return;

    final ok = await _controller.addEmployee(result.name, result.position);
    if (!mounted) return;
    _showMessage(
      ok ? 'Employee added.' : (_controller.error ?? 'Could not add employee.'),
    );
  }

  Future<void> _editEmployee(Employee employee) async {
    final result = await showEmployeeFormDialog(context, employee: employee);
    if (result == null || !mounted) return;

    final ok = await _controller.updateEmployee(
      employee.id,
      result.name,
      result.position,
    );
    if (!mounted) return;
    _showMessage(
      ok
          ? 'Employee updated.'
          : (_controller.error ?? 'Could not update employee.'),
    );
  }

  Future<void> _deleteEmployee(Employee employee) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete employee'),
        content: Text('Delete ${employee.name}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final ok = await _controller.deleteEmployee(employee.id);
    if (!mounted) return;
    _showMessage(
      ok
          ? 'Employee deleted.'
          : (_controller.error ?? 'Could not delete employee.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Management'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _controller.loadEmployees,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addEmployee,
        icon: const Icon(Icons.person_add),
        label: const Text('Add employee'),
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => Column(
          children: [
            if (_controller.isLoading) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: TextField(
                    onChanged: _controller.setSearchQuery,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search by name or position',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final employees = _controller.employees;

    if (_controller.isLoading && employees.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_controller.error != null && employees.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(_controller.error!),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: _controller.loadEmployees,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (employees.isEmpty) {
      return const Center(
        child: Text('No employees yet. Tap "Add employee" to create one.'),
      );
    }
    
    final visible = _controller.filteredEmployees;
    if (visible.isEmpty) {
      return const Center(child: Text('No employees match your search.'));
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          itemCount: visible.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final employee = visible[index];
            return Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(
                    employee.name.isNotEmpty
                        ? employee.name[0].toUpperCase()
                        : '?',
                  ),
                ),
                title: Text(employee.name),
                subtitle: Text(employee.position),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Edit',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _editEmployee(employee),
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteEmployee(employee),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}