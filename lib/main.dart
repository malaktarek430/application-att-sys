import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/course_provider.dart';
import 'providers/attendance_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/instructor/instructor_dashboard_screen.dart';
import 'screens/student/student_dashboard_screen.dart';
import 'screens/shared/settings_screen.dart';
import 'screens/student/scan_qr_screen.dart';
import 'screens/shared/profile_screen.dart';
import 'screens/instructor/reports_screen.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // We can let the DatabaseService connect on login, or here.
  // Ideally, close connection on app exit, but mobile apps are tricky.
  runApp(const AttendanceApp());
}

class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CourseProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Attendance System',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            ),
            darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.deepPurple,
                brightness: Brightness.dark,
              ),
            ),
            themeMode: themeProvider.themeMode,
            home: const AuthGateway(),
            routes: {
              '/settings': (context) => const SettingsScreen(),
              '/scan_qr': (context) => const ScanQRScreen(),
              '/profile': (context) => const ProfileScreen(),
              '/reports': (context) => const InstructorReportsScreen(),
            },
          );
        },
      ),
    );
  }
}

class AuthGateway extends StatelessWidget {
  const AuthGateway({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.currentUser == null) {
      return const LoginScreen();
    }

    if (authProvider.isInstructor) {
      return const InstructorDashboardScreen();
    } else {
      return const StudentDashboardScreen();
    }
  }
}
