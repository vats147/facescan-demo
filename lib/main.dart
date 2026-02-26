import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/constants/app_colors.dart';
import 'features/home/home_screen.dart';
import 'features/admin/admin_login_screen.dart';
import 'features/admin/admin_dashboard_screen.dart';
import 'features/admin/registration/register_screen.dart';
import 'features/admin/logs/logs_screen.dart';
import 'features/admin/employees/employee_list_screen.dart';
import 'features/face_scan/face_scan_screen.dart';
import 'features/punch_code/punch_code_screen.dart';
import 'features/success/success_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const SmartEntryApp());
}

class SmartEntryApp extends StatelessWidget {
  const SmartEntryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartEntry POC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accent,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/admin/login': (context) => const AdminLoginScreen(),
        '/admin/dashboard': (context) => const AdminDashboardScreen(),
        '/admin/register': (context) => const RegisterScreen(),
        '/admin/logs': (context) => const LogsScreen(),
        '/admin/employees': (context) => const EmployeeListScreen(),
        '/face-scan': (context) => const FaceScanScreen(),
        '/punch-code': (context) => const PunchCodeSelectionScreen(),
        '/success': (context) => const SuccessScreen(),
      },
    );
  }
}
