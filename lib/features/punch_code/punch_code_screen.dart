import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/punch_codes.dart';
import '../../core/database/database_helper.dart';
import '../../core/models/employee.dart';
import '../../core/models/punch_log.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class PunchCodeSelectionScreen extends StatelessWidget {
  const PunchCodeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // In a real app, this would be passed via arguments or state
    // For POC, we'll try to get it from arguments
    final employee = ModalRoute.of(context)!.settings.arguments as Employee?;

    if (employee == null) {
      return const Scaffold(body: Center(child: Text('Error: No employee data')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Action'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          _buildHeader(employee),
          const SizedBox(height: 24),
          const Text(
            'What would you like to do?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.85,
              ),
              itemCount: punchCodes.length,
              itemBuilder: (context, index) {
                final code = punchCodes[index];
                return _buildPunchCard(context, code, employee);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(Employee employee) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.person, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, ${employee.fullName}!',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              Text(
                DateFormat('EEEE, dd MMM • hh:mm a').format(DateTime.now()),
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPunchCard(BuildContext context, PunchCode code, Employee employee) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () => _confirmPunch(context, code, employee),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: code.color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(code.icon, size: 40, color: code.color),
              ),
              const SizedBox(height: 12),
              Text(
                code.code,
                style: TextStyle(color: code.color, fontWeight: FontWeight.bold),
              ),
              Text(
                code.actionName,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmPunch(BuildContext context, PunchCode code, Employee employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm ${code.actionName}'),
        content: Text('Are you sure you want to log this entry for ${employee.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final log = PunchLog(
                id: const Uuid().v4(),
                employeeId: employee.employeeId,
                employeeName: employee.fullName,
                role: employee.role,
                punchCode: code.code,
                punchLabel: code.actionName,
                timestamp: DateTime.now(),
              );
              await DatabaseHelper().insertPunchLog(log);
              if (context.mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pushReplacementNamed(
                  context, 
                  '/success', 
                  arguments: {'employee': employee, 'log': log}
                );
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
