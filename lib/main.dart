import 'package:attendease_pro/app.dart';
import 'package:attendease_pro/providers/attendance_provider.dart';
import 'package:attendease_pro/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  // Required if you use SharedPreferences or local storage in your providers
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    MultiProvider(
      providers: [
        // 1. Auth Provider (Login Logic)
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        
        // 2. Attendance Provider (History & Leaves)
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
      ],
      child: const AttendEaseApp(),
    ),
  );
}



