class Employee {
  final int id;
  final String name;
  final String position;

  const Employee({
    required this.id,
    required this.name,
    required this.position,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] as int,
      name: json['name'] as String,
      position: json['position'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'position': position};
  }
}