class PunchLog {
  final String id;
  final String employeeId;
  final String employeeName;
  final String role;
  final String punchCode;
  final String punchLabel;
  final DateTime timestamp;
  final String? notes;

  PunchLog({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.role,
    required this.punchCode,
    required this.punchLabel,
    required this.timestamp,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'role': role,
      'punchCode': punchCode,
      'punchLabel': punchLabel,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
    };
  }

  factory PunchLog.fromMap(Map<String, dynamic> map) {
    return PunchLog(
      id: map['id'],
      employeeId: map['employeeId'],
      employeeName: map['employeeName'],
      role: map['role'],
      punchCode: map['punchCode'],
      punchLabel: map['punchLabel'],
      timestamp: DateTime.parse(map['timestamp']),
      notes: map['notes'],
    );
  }
}
