import 'package:flutter/material.dart';

import '../data/models/employee.dart';

typedef EmployeeFormResult = ({String name, String position});

/// Opens the add/edit dialog. Pass [employee] to edit, leave it out to add.
/// Returns null if the user cancels.
Future<EmployeeFormResult?> showEmployeeFormDialog(
  BuildContext context, {
  Employee? employee,
}) {
  return showDialog<EmployeeFormResult>(
    context: context,
    builder: (_) => _EmployeeFormDialog(employee: employee),
  );
}

class _EmployeeFormDialog extends StatefulWidget {
  final Employee? employee;

  const _EmployeeFormDialog({this.employee});

  @override
  State<_EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends State<_EmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _positionController;

  bool get _isEditing => widget.employee != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.employee?.name ?? '');
    _positionController =
        TextEditingController(text: widget.employee?.position ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _positionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop((
        name: _nameController.text.trim(),
        position: _positionController.text.trim(),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit employee' : 'Add employee'),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                maxLength: 100,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Name is required'
                    : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _positionController,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Position'),
                onFieldSubmitted: (_) => _submit(),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Position is required'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}