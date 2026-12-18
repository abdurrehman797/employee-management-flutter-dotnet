import 'package:flutter/material.dart';

import 'business_logic/employee_controller.dart';

void main() => runApp(const SmokeTestApp());

class SmokeTestApp extends StatefulWidget {
  const SmokeTestApp({super.key});

  @override
  State<SmokeTestApp> createState() => _SmokeTestAppState();
}

class _SmokeTestAppState extends State<SmokeTestApp> {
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Layer smoke test')),
        body: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            if (_controller.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (_controller.error != null) {
              return Center(child: Text(_controller.error!));
            }
            return ListView(
              children: [
                for (final e in _controller.employees)
                  ListTile(title: Text(e.name), subtitle: Text(e.position)),
              ],
            );
          },
        ),
      ),
    );
  }
}