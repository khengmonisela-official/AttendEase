// lib/providers/auth_provider.dart
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';
import 'package:attendease_pro/core/api_constants.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  bool _isLoading = false;
  bool _isAuthenticated = false;
  User? _currentUser;
  String? _authToken; // NEW: Store the JWT token

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  User? get currentUser => _currentUser;
  String? get token => _authToken;

  
  // 1. CHANGED: Now returns Future<bool> so the UI knows if it worked!
 Future<bool> updateProfile({
    File? newImage, 
    String? newName, 
    String? newPhone, 
    String? newPosition
  }) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    notifyListeners();

    final updatedUser = _currentUser!.copyWith(
      name: newName,
      phoneNumber: newPhone,
      position: newPosition,
      localImage: newImage,
    );

    print("--- PROFILE UPDATE START ---");
    print("1. Calling AuthService.updateProfile...");
    
    // Call the service
    final success = await _authService.updateProfile(updatedUser);
    print("2. AuthService success result: $success");

    if (success) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');
        
        print("3. Fetching fresh data from /auth/me...");
        if (token != null) {
           final userResponse = await http.get(
              Uri.parse('${ApiConstants.baseUrl}/auth/me'), 
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
           );
           
           print("4. Server responded with status: ${userResponse.statusCode}");
           print("5. RAW JSON DATA: ${userResponse.body}");
           
           if (userResponse.statusCode == 200) {
              _currentUser = User.fromJson(jsonDecode(userResponse.body));
              print("6. SUCCESS! JSON parsed perfectly into User model.");
           } else {
              _currentUser = updatedUser; 
           }
        }
      } catch (e) {
        print("!!! ERROR DURING JSON FETCH/PARSE: $e !!!");
        _currentUser = updatedUser; 
      }
    }

    print("--- PROFILE UPDATE END ---");
    _isLoading = false;
    notifyListeners();
    return success; 
  }

  // 1. ADD 'rememberMe' PARAMETER
  Future<bool> login(String email, String password, bool rememberMe) async {
    _isLoading = true;
    notifyListeners();

    final user = await _authService.login(email, password);

    if (user != null) {
      _currentUser = user;
      _isAuthenticated = true;
      
      // 2. APPLY THE REMEMBER ME LOGIC
      final prefs = await SharedPreferences.getInstance();
      
      if (rememberMe) {
        // Save the token and remember status so they don't have to log in tomorrow
        await prefs.setBool('remember_me', true);
        
        // Note: Assuming _authService.login already saved 'auth_token' inside the service,
        // but if it didn't, you would save it here like this:
        // await prefs.setString('auth_token', user.token);
      } else {
        // If false, we wipe old preferences to ensure a clean slate next time
        await prefs.setBool('remember_me', false);
        // Depending on your security rules, you might also avoid saving the token entirely here 
        // if rememberMe is false, keeping it only in memory (_authToken).
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _isLoading = false;
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }

  // --- SESSION RECOVERY (Remember Me) ---
  Future<void> checkLoginStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rememberMe = prefs.getBool('remember_me') ?? false;
      final token = prefs.getString('auth_token');

      if (rememberMe && token != null) {
        _isAuthenticated = true;
        _authToken = token;
        
        // CRITICAL FIX: Fetch the user's data so the UI isn't blank!
        try {
          print("Fetching fresh user data for returning user...");
          final userResponse = await http.get(
            Uri.parse('${ApiConstants.baseUrl}/auth/me'), 
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          );

          if (userResponse.statusCode == 200) {
            _currentUser = User.fromJson(jsonDecode(userResponse.body));
            print("SUCCESS: User restored!");
          } else {
            print("WARNING: Token might be expired or invalid.");
            // Optional: If token is dead, force them back to login
            // _isAuthenticated = false; 
          }
        } catch (e) {
          print("WARNING: Could not fetch user data (Offline or API down): $e");
        }

      } else {
        // No session found, stay on login
        _isAuthenticated = false;
        _authToken = null;
        _currentUser = null;
      }
    } catch (e) {
      print("Error checking login status: $e");
      _isAuthenticated = false;
    }
    
    notifyListeners(); // This tells the UI to update with the fresh user data!
  }

  // 3. SECURE LOGOUT (Wipe the memory!)
  Future<void> logout() async {
    _isAuthenticated = false;
    _currentUser = null;
    _authToken = null; 
    
    // CRITICAL FIX: Actually delete the token from the device so they can't force their way back in
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('remember_me');

    notifyListeners();
  }
  
}
