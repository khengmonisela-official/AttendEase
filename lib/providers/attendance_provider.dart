// ignore_for_file: avoid_print

import 'dart:async';
import 'package:attendease_pro/models/leave_balance.dart';
import 'package:attendease_pro/services/attendance_service.dart';
import 'package:attendease_pro/services/leave_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import '../models/history_item.dart';


class AttendanceProvider with ChangeNotifier {
  // --- SERVICE INITIALIZATION ---
  final AttendanceService _service = AttendanceService();

  final LeaveService _leaveService = LeaveService(); // Initialize

  bool _isCheckedIn = false;
  bool _isLoading = false;
  DateTime? _checkInTime; 

  int _currentSkip = 0;
  final int _limit = 20;
  bool _hasMoreData = true;

  bool get isCheckedIn => _isCheckedIn;
  bool get isLoading => _isLoading;
  DateTime? get checkInTime => _checkInTime;

  String _currentFormattedTime = ""; 
  String _currentDurationStr = "00:00:00";
  Timer? _ticker;

  String get currentFormattedTime => _currentFormattedTime;
  String get currentDurationStr => _currentDurationStr;




  // 1. Update the list to use the Model
  List<LeaveBalance> _leaveBalances = [
    LeaveBalance(type: 'Annual', available: 12.0, total: 12.0),
    LeaveBalance(type: 'Sick', available: 6.0, total: 6.0),
    LeaveBalance(type: 'Casual', available: 3.0, total: 3.0),
    LeaveBalance(type: 'Special', available: 5.0, total: 5.0),
  ];

  List<LeaveBalance> get leaveBalances => _leaveBalances;

  List<HistoryItem> _history = [];
  List<HistoryItem> get history => _history;

  // --- ADDED: INITIALIZATION LOGIC ---
  AttendanceProvider() {
    _initData();
  }

  // --- UPDATED INIT DATA: Respects the "One Shift Per Day" rule ---
  Future<void> _initData() async {
    _isLoading = true;
    _currentSkip = 0;       // <--- ADD THIS
    _hasMoreData = true;
    notifyListeners();

    final attendanceData = await _service.getInitialHistory();
    final leaveData = await _leaveService.getLeaveHistory(skip: _currentSkip, limit: _limit);

    // OVERWRITE LOCAL BALANCES WITH DATABASE BALANCES ---
    final liveBalances = await _leaveService.getLiveBalances();
    if (liveBalances != null) {
      _leaveBalances = [
        LeaveBalance(type: 'Annual', available: (liveBalances['Annual'] ?? 12.0).toDouble(), total: 12.0),
        LeaveBalance(type: 'Sick', available: (liveBalances['Sick'] ?? 6.0).toDouble(), total: 6.0),
        LeaveBalance(type: 'Casual', available: (liveBalances['Casual'] ?? 3.0).toDouble(), total: 3.0),
        LeaveBalance(type: 'Special', available: (liveBalances['Special'] ?? 5.0).toDouble(), total: 5.0),
      ];
    }

    _history = [...attendanceData, ...leaveData];
    _history.sort((a, b) => b.date.compareTo(a.date));

    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);
    
    // 1. Check if they already finished a shift today
    if (hasCompletedShiftToday) {
      print("SYSTEM: Shift already completed today. Locking check-in.");
      _isCheckedIn = false;
      _checkInTime = null;
    } 
    // 2. Check if they are currently working
    else {
      try {
        final activeShift = _history.firstWhere(
          (item) => item.date == today && 
                    item.type == 'Attendance' && 
                    !item.subtitle.contains('-') 
        );

        _isCheckedIn = true;
        final timeString = activeShift.subtitle.replaceAll("Started at ", "").trim();

          try {
              // CRITICAL FIX: Use 'h:mm a' instead of 'hh:mm a' to prevent crashes on single-digit hours!
              final parsedTime = DateFormat('h:mm a').parse(timeString);
              _checkInTime ??= DateTime(now.year, now.month, now.day, parsedTime.hour, parsedTime.minute);
                print("SUCCESS: Restored active shift! Timer resuming from $timeString");
            } catch (e) {
                _checkInTime = now; 
            }
      } catch (e) {
        print("SYSTEM: Brand new day. Ready for Check In.");
        _isCheckedIn = false;
        _checkInTime = null;
      }
    }

    _isLoading = false;
    notifyListeners();
  }

// --- PAGINATION LOGIC ---
  Future<void> fetchMoreData() async {
    // If we are already loading, or if the database is empty, stop!
    if (_isLoading || !_hasMoreData) return;

    _isLoading = true;
    notifyListeners();

    _currentSkip += _limit; // Move to the next page (e.g., skip the first 20)

    print("Fetching next $_limit items starting from $_currentSkip...");

    // Fetch the next batch
    final moreAttendance = await _service.getInitialHistory(skip: _currentSkip, limit: _limit);
    final moreLeaves = await _leaveService.getLeaveHistory(skip: _currentSkip, limit: _limit);

    // If both return empty, we reached the very end of the database!
    if (moreAttendance.isEmpty && moreLeaves.isEmpty) {
      _hasMoreData = false;
      print("End of history reached.");
    } else {
      
      // ---------------------------------------------------------
      // CRITICAL FIX: The Duplicate Destroyer!
      // ---------------------------------------------------------
      final newItems = [...moreAttendance, ...moreLeaves];
      
      for (var item in newItems) {
        // Look through our current list. If this item's ID is NOT there, add it!
        if (!_history.any((existingItem) => existingItem.id == item.id)) {
          _history.add(item);
        } else {
          print("Silently dropped duplicate item: ${item.id}");
        }
      }
      // ---------------------------------------------------------

      // Re-sort everything chronologically 
      _history.sort((a, b) => b.date.compareTo(a.date));
    }

    _isLoading = false;
    notifyListeners();
  }

  // Public method for Pull-to-Refresh
  Future<void> refreshData() async {

    print("Pull-to-refresh triggered! Fetching fresh data...");
    await _initData(); // Re-runs the exact same safe loading logic
  }


  // --- TIMER LOGIC ---
  @override
  void dispose() {
    _ticker?.cancel(); // Safety fix: Stop timer when provider is destroyed
    super.dispose();
  }

  void startClock() {
    _ticker?.cancel(); 
    _currentFormattedTime = DateFormat('EEEE, d MMM • HH:mm:ss').format(DateTime.now());
    _updateDuration();
    notifyListeners();

    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      _currentFormattedTime = DateFormat('EEEE, d MMM • HH:mm:ss').format(DateTime.now());
      _updateDuration();
      notifyListeners(); 
    });
  }

  void _updateDuration() {
    if (_isCheckedIn && _checkInTime != null) {
      final duration = DateTime.now().difference(_checkInTime!);
      String twoDigits(int n) => n.toString().padLeft(2, "0");
      final hours = twoDigits(duration.inHours);
      final minutes = twoDigits(duration.inMinutes.remainder(60));
      final seconds = twoDigits(duration.inSeconds.remainder(60));
      _currentDurationStr = "$hours:$minutes:$seconds";
    } else {
      _currentDurationStr = "00:00:00";
    }
  }

  // GETTER: Get only this month's history
  List<HistoryItem> get currentMonthHistory {
    final now = DateTime.now();
    return _history.where((item) {
      try {
        final itemDate = DateTime.parse(item.date);
        return itemDate.month == now.month && itemDate.year == now.year;
      } catch (e) {
        return false; // Skip malformed dates
      }
    }).toList();
  }

  // --- ATTENDANCE LOGIC ---
  String get totalHoursWorked {
    int totalMinutes = 0;
    // We only loop through currentMonthHistory
    for (var item in currentMonthHistory) {
      totalMinutes += item.minutesWorked;
    }

    int hours = totalMinutes ~/ 60;
    int minutes = totalMinutes % 60;
    return "${hours}h ${minutes}m";
  }

  String get totalAttendanceDays {
    final Set<String> uniqueDays = {};
    for (var item in currentMonthHistory) {
      if (item.type == 'Attendance') uniqueDays.add(item.date);
    }

    if (_isCheckedIn) {
      uniqueDays.add(DateFormat('yyyy-MM-dd').format(DateTime.now()));
    }
    return "${uniqueDays.length} Day(s)";
  }
// --- ADD THIS GETTER ---
  // Checks if there is already a completed shift for today
  bool get hasCompletedShiftToday {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return _history.any((item) => 
      item.date == today && 
      item.type == 'Attendance' && 
      item.subtitle.contains('-') 
    );
  }
  
  // --- ATTENDANCE LOGIC (Updated to properly sync Check-out ID) ---
  Future<void> toggleCheckIn() async {
    _isLoading = true;
    notifyListeners();
    
    final now = DateTime.now();

    // ----------------------------------------
    // CHECK OUT LOGIC
    // ----------------------------------------
    if (_isCheckedIn) {
      final today = DateFormat('yyyy-MM-dd').format(now);
      final duration = now.difference(_checkInTime!);
      const int companyEndHour = 17;
      final DateTime endTime = DateTime(now.year, now.month, now.day, companyEndHour, 0);
      String checkoutStatus = now.isBefore(endTime) ? "Early Leaver" : "Completed";

      // CRITICAL FIX: Don't rely on item.title! Match the exact shift logic used in _initData.
      final int index = _history.indexWhere((item) => 
        item.date == today && 
        item.type == 'Attendance' && 
        !item.subtitle.contains('-') 
      );

      if (index != -1) {
        final updatedItem = _history[index].copyWith(
          title: 'Shift Completed',
          // Use 'h:mm a' here too for consistency
          subtitle: '${DateFormat('h:mm a').format(_checkInTime!)} - ${DateFormat('h:mm a').format(now)}',
          status: checkoutStatus,
          minutesWorked: duration.inMinutes, // This is what pushes to totalHoursWorked!
        );
        
        final success = await _service.postAttendance(updatedItem);
        
        if (success) {
           _history[index] = updatedItem; // Updates the local list so the getter recalculates!
        } else {
           print("WARNING: Checkout failed on server. UI updated locally.");
        }
      } else {
         print("ERROR: Could not find active shift in history to check out!");
      }

      _isCheckedIn = false;
      _checkInTime = null;
    }

    // ----------------------------------------
    // CHECK IN LOGIC
    // ----------------------------------------
    else {
      _checkInTime = now;
      _isCheckedIn = true;
      final DateTime deadline = DateTime(now.year, now.month, now.day, 8, 5);
      String status = now.isAfter(deadline) ? "Late" : "OnTime";

      // Create a temporary item for the UI
      final tempItem = HistoryItem(
        id: "0", // Send 0 or a temp string, FastAPI will ignore it and create a real ID
        type: 'Attendance',
        date: DateFormat('yyyy-MM-dd').format(now),
        title: 'Checked In',
        subtitle: 'Started at ${DateFormat('hh:mm a').format(now)}',
        status: status,
        minutesWorked: 0,
      );

      // 1. Post to FastAPI
      final success = await _service.postAttendance(tempItem);
      
      if (success) {
        // 2. CRITICAL FIX: Fetch the history immediately to get the REAL database ID!
        print("Fetching real ID from database...");
        await refreshData(); // Reuses your pull-to-refresh logic to sync the list!
      } else {
        // Fallback if offline
        _history.insert(0, tempItem);
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // 2. Updated Submit Logic (Backend Synchronized)
  Future<String?> submitLeave({
    required String type, 
    required String duration, 
    required String reason, 
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    double daysToDeduct = (duration == 'Full Day') 
        ? (toDate.difference(DateTime(fromDate.year, fromDate.month, fromDate.day)).inDays + 1).toDouble() 
        : 0.5;

    // Local check to prevent sending a bad request to the server
    final balanceIndex = _leaveBalances.indexWhere((b) => b.type == type);
    if (balanceIndex == -1 || _leaveBalances[balanceIndex].available < daysToDeduct) {
      return "Insufficient balance!";
    }

    _isLoading = true;
    notifyListeners();

    final newItem = HistoryItem(
      id: "0", // The backend will assign the real ID
      type: 'Leave',
      date: DateFormat('yyyy-MM-dd').format(fromDate),
      title: '$type Leave',
      subtitle: '$reason ($daysToDeduct day(s) • $duration)',
      status: 'Pending',
      minutesWorked: 0,
    );

    // Send the request to Python
    final success = await _leaveService.requestLeave(newItem);

    if (success) {
      print("Leave submitted successfully to Python!");
      
      // CRITICAL FIX: Instead of doing fake math locally, we ask Python for the real numbers!
      // This function already calls `_initData()`, which fetches both History AND live Balances!
      await refreshData(); 
      
    } else {
      _isLoading = false;
      notifyListeners();
      return "Failed to submit leave. Please check your connection.";
    }

    _isLoading = false;
    notifyListeners();
    return null;
  }

}
  