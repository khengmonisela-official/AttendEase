// lib/services/leave_service.dart
// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/history_item.dart';
import '../core/api_constants.dart'; // Import your constants!

class LeaveService {
  
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // --- 1. Fetch Balances ---
  Future<Map<String, double>> fetchBalances() async {
    try {
      final token = await _getToken();
      if (token != null) {
        final response = await http.get(
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.leaveBalancesEndpoint}'),
          headers: {'Authorization': 'Bearer $token'},
        );

        if (response.statusCode == 200) {
          print("SUCCESS: Live Leave Balances Fetched!");
          final Map<String, dynamic> data = jsonDecode(response.body);
          return data.map((key, value) => MapEntry(key, (value as num).toDouble()));
        }
      }
    } catch (e) {
      print("WARNING: Live balances failed. Using mock. Error: $e");
    }

    await Future.delayed(const Duration(milliseconds: 500));
    return {'Annual': 12.0, 'Sick': 6.0, 'Casual': 3.0, 'Special': 5.0};
  }

  // --- 2. Get Leave History ---
  Future<List<HistoryItem>> getLeaveHistory({required int skip, required int limit}) async {
    try {
      final token = await _getToken();
      if (token != null) {
        final response = await http.get(
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.leaveHistoryEndpoint}'),
          headers: {'Authorization': 'Bearer $token'},
        );

        if (response.statusCode == 200) {
          print("SUCCESS: Live Leave History Fetched!");
          final List<dynamic> data = jsonDecode(response.body);
          return data.map((json) => HistoryItem.fromJson(json)).toList();
        }
      }
    } catch (e) {
      print("WARNING: Live leave history failed. Using mock. Error: $e");
    }

    await Future.delayed(const Duration(milliseconds: 800));
    return [
      HistoryItem(
        id: "L001", type: 'Leave', date: '2026-02-10', 
        title: 'Annual Leave', subtitle: 'Mock Data (3.0 day(s))', // Changed text to spot mock easily!
        status: 'Approved', minutesWorked: 0,
      ),
    ];
  }

  // --- 3. Submit Leave Request ---
  Future<bool> requestLeave(HistoryItem request) async {
    try {
      final token = await _getToken();
      if (token != null) {
        final response = await http.post(
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.leaveRequestEndpoint}'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(request.toJson()), 
        );

        if (response.statusCode == 200) {
          print("SUCCESS: Leave requested on live server!");
          return true;
        } else {
          print("ERROR: Live request failed with status ${response.statusCode}: ${response.body}");
        }
      }
    } catch (e) {
      print("WARNING: Live request failed. Falling back to mock. Error: $e");
    }

    await Future.delayed(const Duration(seconds: 1));
    return true; 
  }

  // --- ADD THIS TO LEAVE SERVICE ---
  Future<Map<String, dynamic>?> getLiveBalances() async {
    try {
      final token = await _getToken();
      if (token == null) return null;

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/leave/balances'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body); // Returns {'Annual': 11.0, 'Sick': 6.0, ...}
      }
    } catch (e) {
      print("Failed to fetch live balances: $e");
    }
    return null;
  }
  
}


