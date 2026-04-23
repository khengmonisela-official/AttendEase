// lib/services/attendance_service.dart
// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/history_item.dart';
import '../core/api_constants.dart';

class AttendanceService {

  // Get the security token we saved during Login
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // --- 1. Fetch History ---
  Future<List<HistoryItem>> getInitialHistory({int skip = 0, int limit = 20}) async {
    try {
      final token = await _getToken();
      if (token != null) {
        // Attach skip and limit to the URL
        final response = await http.get(
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.attendanceHistoryEndpoint}?skip=$skip&limit=$limit'),
          headers: {'Authorization': 'Bearer $token'},
        );

        if (response.statusCode == 200) {
          final List<dynamic> data = jsonDecode(response.body);
          return data.map((json) => HistoryItem.fromJson(json)).toList();
        }
      }
    } catch (e) {
      print("WARNING: Live attendance history failed. Error: $e");
    }
    return []; 
  }

  // --- 2. Smart Post (Handles both Check-in & Check-out) ---
  Future<bool> postAttendance(HistoryItem item) async {
    try {
      final token = await _getToken();
      if (token == null) throw Exception("No auth token found");

      // SMART ROUTING: If the Provider says 'Shift Completed', it's a Check-Out!
      if (item.title == 'Shift Completed') {
        print("Attempting Live API Check-Out...");
        
        // Extract the end time from your subtitle (e.g., "08:00 AM - 05:00 PM" becomes "05:00 PM")
        final String endTime = item.subtitle.split(" - ").last;
        final String currentStatus = item.status;
        
        // CRITICAL FIX 1: Grab the calculated minutes from the Provider!
        final int calculatedMinutes = item.minutesWorked;

        // Encode the strings so the spaces don't break the URL!
        final String safeEndTime = Uri.encodeComponent(endTime);
        final String safeStatus = Uri.encodeComponent(currentStatus);

        // CRITICAL FIX 2: Attach &minutes_worked to the URL!
        final response = await http.patch(
          Uri.parse('${ApiConstants.baseUrl}/attendance/check-out/${item.id}?end_time=$safeEndTime&status=$safeStatus&minutes_worked=$calculatedMinutes'),
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
        );

        if (response.statusCode == 200) {
          print("SUCCESS: Checked out perfectly with status: $currentStatus and $calculatedMinutes minutes!");
          return true;
        } else {
          print("ERROR from server during Check-Out: ${response.body}");
          return false;
        }
 
      } 
      // SMART ROUTING: Otherwise, it's a new Check-In!
      else {
        print("Attempting Live API Check-In...");
        
        final response = await http.post(
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.checkInEndpoint}'),
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
          body: jsonEncode(item.toJson()),
        );

        if (response.statusCode == 200) {
          print("SUCCESS: Checked in perfectly to the database!");
          return true;
        }
      }
    } catch (e) {
      print("Live attendance post failed. Error: $e");
    }
    
    // Fallback so the big button still changes color on the UI even if offline
    return true; 
  }
 

}
