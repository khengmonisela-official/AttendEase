import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_avatar.dart';
import '../widgets/stat_card.dart';
import '../widgets/history_card.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int)? onNavigate;
  const DashboardScreen({super.key, this.onNavigate});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceProvider>().startClock();
    });
  }

  // ==========================================
  // HELPER: Extract minutes from "12h 30m" for animation
  // ==========================================
  int _parseTotalMinutes(String timeStr) {
    try {
      final parts = timeStr.split(' ');
      int h = int.parse(parts[0].replaceAll(RegExp(r'[^0-9]'), ''));
      int m = int.parse(parts[1].replaceAll(RegExp(r'[^0-9]'), ''));
      return (h * 60) + m;
    } catch (e) {
      return 0;
    }
  }

  // ==========================================
  // HELPER: Extract days from "5 Day(s)" for animation
  // ==========================================
  int _parseTotalDays(String daysStr) {
    try {
      return int.parse(daysStr.replaceAll(RegExp(r'[^0-9]'), ''));
    } catch (e) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SafeArea(
        // 1. ADDED PULL-TO-REFRESH
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            // Manually triggers the API call to get fresh data
            await context.read<AttendanceProvider>().refreshData();
          },
          child: SingleChildScrollView(
            // CRITICAL: AlwaysScrollable allows Pull-to-Refresh even on short screens
            physics: const AlwaysScrollableScrollPhysics(), 
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- HEADER SECTION ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Selector<AttendanceProvider, String>(
                          selector: (_, p) => p.currentFormattedTime,
                          builder: (context, time, _) => Text(
                            time.isEmpty ? "Synchronizing..." : time,
                            style: const TextStyle(
                              color: AppColors.textSub, 
                              fontSize: 13, 
                              fontFeatures: [FontFeature.tabularFigures()]
                            ),
                          ),
                        ),
                        Text(
                          "Hi, ${user?.name ?? 'User'} 👋", 
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textMain)
                        ),
                      ],
                    ),
                    CustomAvatar(
                      imageUrl: user?.avatarUrl,
                      localFile: user?.localImage,
                      size: 50.0,
                      onTap: () => widget.onNavigate?.call(3),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // --- CHECK-IN CARD ---
                _buildAttendanceActionCard(context),

                const SizedBox(height: 24),

                // --- STATS GRID WITH ANIMATIONS ---
                Row(
                  children: [
                    Expanded(
                      child: Selector<AttendanceProvider, String>(
                        selector: (_, p) => p.totalHoursWorked,
                        builder: (context, totalHoursStr, _) {
                          // Extract raw minutes
                          final totalMins = _parseTotalMinutes(totalHoursStr);
                          
                          // 2. ANIMATE TOTAL HOURS (Counts up smoothly)
                          return TweenAnimationBuilder<int>(
                            tween: IntTween(begin: 0, end: totalMins),
                            duration: const Duration(milliseconds: 1500),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) {
                              // Re-format the animated number back into a clean string
                              final h = value ~/ 60;
                              final m = value % 60;
                              
                              return StatCard(
                                icon: Icons.schedule, 
                                label: "Total Hours", 
                                value: "${h}h ${m}m", // e.g. "12h 30m"
                                backgroundColor: AppColors.successBg,
                                iconColor: AppColors.success,
                              );
                            }
                          );
                        }
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Selector<AttendanceProvider, String>(
                        selector: (_, p) => p.totalAttendanceDays,
                        builder: (context, totalDaysStr, _) {
                          // Extract raw days
                          final totalDays = _parseTotalDays(totalDaysStr);
                          
                          // 3. ANIMATE ATTENDANCE DAYS
                          return TweenAnimationBuilder<int>(
                            tween: IntTween(begin: 0, end: totalDays),
                            duration: const Duration(milliseconds: 1500),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) {
                              return StatCard(
                                icon: Icons.calendar_today, 
                                label: "Attendance", 
                                value: "$value Day(s)",
                                backgroundColor: AppColors.primary.withValues(alpha: .1),
                                iconColor: AppColors.primary,
                              );
                            }
                          );
                        }
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),

                // --- RECENT ACTIVITY ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Recent Activity", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () => widget.onNavigate?.call(1), 
                      child: const Text("View All", style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
                    )
                  ],
                ),
                // Activity List
                Consumer<AttendanceProvider>(
                  builder: (context, provider, _) {
                    if (provider.history.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: Text("No activity recorded yet.", style: TextStyle(color: AppColors.textSub))),
                      );
                    }

                    final recentItems = provider.currentMonthHistory.take(4).toList(); 

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(), 
                      itemCount: recentItems.length,
                      itemBuilder: (context, index) {
                        return HistoryCard(item: recentItems[index]);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Keep your existing _buildAttendanceActionCard EXACTLY the same here ---
  Widget _buildAttendanceActionCard(BuildContext context) {
    return Consumer<AttendanceProvider>(
      builder: (context, provider, _) {
        final bool isDoneForToday = provider.hasCompletedShiftToday;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .05), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: (provider.isLoading || isDoneForToday) ? null : () async {
                  if (provider.isCheckedIn) {
                    final bool? confirm = await showDialog<bool>(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          title: const Row(
                            children: [
                              Icon(Icons.warning_amber_rounded, color: AppColors.danger),
                              SizedBox(width: 8),
                              Text("Confirm Check Out", style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          content: const Text(
                            "Are you sure you want to end your shift? You will not be able to check in again today.",
                            style: TextStyle(color: AppColors.textSub, fontSize: 16),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text("Cancel", style: TextStyle(color: AppColors.textSub)),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.danger,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text("Check Out", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        );
                      },
                    );

                    if (confirm == true) {
                      provider.toggleCheckIn();
                    }
                  } else {
                    provider.toggleCheckIn();
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 120, width: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isDoneForToday
                          ? [Colors.grey.shade400, Colors.grey.shade600]
                          : provider.isCheckedIn 
                              ? [AppColors.danger, const Color(0xFFDC2626)] 
                              : [AppColors.success, const Color(0xFF059669)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isDoneForToday ? Colors.grey : provider.isCheckedIn ? AppColors.danger : AppColors.success).withValues(alpha: 0.4),
                        blurRadius: 20, offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  alignment: Alignment.center,
                  child: provider.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Icon(
                          isDoneForToday ? Icons.check_circle : Icons.fingerprint, 
                          size: 60, 
                          color: Colors.white
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isDoneForToday 
                    ? "Done for Today" 
                    : provider.isCheckedIn ? "Check Out" : "Check In",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              
              Selector<AttendanceProvider, String>(
                selector: (_, p) => p.currentDurationStr,
                builder: (context, duration, _) => Text(
                  isDoneForToday
                      ? "Great job today! See you tomorrow."
                      : provider.isCheckedIn 
                          ? "Working Duration: $duration" 
                          : "Shift starts at 09:00 AM",
                  style: TextStyle(
                    color: (isDoneForToday || !provider.isCheckedIn) ? AppColors.textSub : AppColors.success, 
                    fontSize: 14, 
                    fontWeight: provider.isCheckedIn ? FontWeight.w600 : FontWeight.normal,
                    fontFeatures: const [FontFeature.tabularFigures()]
                  ),
                ),
              ),
            ],
          ),
        );
      }
    );
  }
}