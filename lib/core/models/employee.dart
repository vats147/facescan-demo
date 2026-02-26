import 'dart:convert';

class Employee {
  final String id;
  final String employeeId;
  final String fullName;
  final String role;
  final String department;
  final String imagePath;
  final List<double>? faceEmbedding;
  final DateTime registeredAt;

  Employee({
    required this.id,
    required this.employeeId,
    required this.fullName,
    required this.role,
    this.department = '',
    required this.imagePath,
    this.faceEmbedding,
    required this.registeredAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employeeId': employeeId,
      'fullName': fullName,
      'role': role,
      'department': department,
      'imagePath': imagePath,
      'faceEmbedding': faceEmbedding != null ? jsonEncode(faceEmbedding) : null,
      'registeredAt': registeredAt.toIso8601String(),
    };
  }

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      id: map['id'],
      employeeId: map['employeeId'],
      fullName: map['fullName'],
      role: map['role'],
      department: map['department'] ?? '',
      imagePath: map['imagePath'],
      faceEmbedding: map['faceEmbedding'] != null
          ? List<double>.from(jsonDecode(map['faceEmbedding']))
          : null,
      registeredAt: DateTime.parse(map['registeredAt']),
    );
  }
}
