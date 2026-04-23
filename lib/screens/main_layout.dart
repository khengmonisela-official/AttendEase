// lib/screens/main_layout.dart

import 'package:flutter/material.dart';
import '../theme/app_colors.dart'; //
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'leave_screen.dart';
import 'profile_screen.dart'; 

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  void _switchTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Using PopScope to prevent accidental app exit on Android
    return PopScope(
      canPop: _currentIndex == 0, // Only allow system back to exit if on Dashboard
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentIndex != 0) {
          _switchTab(0); // Go back to Dashboard instead of exiting
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: [
            DashboardScreen(onNavigate: _switchTab),
            const HistoryScreen(),
            const LeaveScreen(),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: Colors.grey.shade200)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02), 
                blurRadius: 10, 
                offset: const Offset(0, -4)
              )
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _switchTab,
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.surface,
            selectedItemColor: AppColors.primary, // Using your theme
            unselectedItemColor: AppColors.textSub, 
            selectedFontSize: 12,
            unselectedFontSize: 12,
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined), 
                activeIcon: Icon(Icons.dashboard), 
                label: 'Dashboard'
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history_outlined), 
                activeIcon: Icon(Icons.history), // Consistency fix
                label: 'History'
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.event_note_outlined), 
                activeIcon: Icon(Icons.event_note), 
                label: 'Leaves'
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline), 
                activeIcon: Icon(Icons.person), 
                label: 'Profile'
              ),
            ],
          ),
        ),
      ),
    );
  }
}