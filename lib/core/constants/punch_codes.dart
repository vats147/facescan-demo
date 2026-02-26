import 'package:flutter/material.dart';

class PunchCode {
  final String code;
  final String label;
  final String actionName;
  final String description;
  final IconData icon;
  final Color color;

  PunchCode({
    required this.code,
    required this.label,
    required this.actionName,
    required this.description,
    required this.icon,
    required this.color,
  });
}

final List<PunchCode> punchCodes = [
  PunchCode(
    code: 'P01',
    label: 'P01',
    actionName: 'Check In',
    description: 'Starting your work day',
    icon: Icons.login,
    color: const Color(0xFF10B981),
  ),
  PunchCode(
    code: 'P02',
    label: 'P02',
    actionName: 'Check Out',
    description: 'Ending your work day',
    icon: Icons.logout,
    color: const Color(0xFFF97316),
  ),
  PunchCode(
    code: 'P03',
    label: 'P03',
    actionName: 'Site Visit',
    description: 'Visiting a floor/area',
    icon: Icons.location_on,
    color: const Color(0xFF3B82F6),
  ),
  PunchCode(
    code: 'P04',
    label: 'P04',
    actionName: 'Break / Return',
    description: 'Mid-shift action',
    icon: Icons.coffee,
    color: const Color(0xFF8B5CF6),
  ),
];
