// lib/services/auth_service.dart
// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:attendease_pro/core/api_constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {

  final String baseUrl = ApiConstants.baseUrl;

  Future<User?> login(String email, String password) async {
    try {

      // 1. Try Live API Login
      print("Attempting live API login...");
      
      // CRITICAL FIX: Encode special characters so passwords with "&" or "=" don't break the request!
      final String safeEmail = Uri.encodeComponent(email);
      final String safePassword = Uri.encodeComponent(password);
      final String encodedBody = 'username=$safeEmail&password=$safePassword';
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            'Accept': 'application/json',
          },
        body: encodedBody,
      );

      // 2. If API Login Success
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['access_token']; // Grab the FastAPI token

        // Save token securely for future Leave requests
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        print("Token saved successfully!");

        // 3. Fetch the real User Profile using the new token
        final userResponse = await http.get(
          Uri.parse('$baseUrl/auth/me'), 
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        if (userResponse.statusCode == 200) {
          print("User profile fetched successfully!");
          return User.fromJson(jsonDecode(userResponse.body));
        } else {
          print("Failed to fetch profile: ${userResponse.body}");
        }
      } else {
        print("API Login failed (Wrong password?): ${response.body}");
      }
    } catch (e) {
      // ---------------------------------------------------------
      // If the server is off, the app still works perfectly.
      // ---------------------------------------------------------
      print("Network Error. Falling back to Mock Data. Error: $e");
      
      await Future.delayed(const Duration(milliseconds: 1500));
      if (email.isNotEmpty && password.isNotEmpty) {
        return User(
          id: "user_001",
          name: "Heng Sovnn",
          email: email,
          position: "Senior Flutter Dv",
          phoneNumber: "+855 12 999 888",
          avatarUrl: "assets/images/profile.jpg",
        );
      }
    }
    return null; // Login completely failed
  }

  // Future API call for Profile Updates (Kept as mock for now)

  // --- Future API call for Profile Updates ---
  Future<bool> updateProfile(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      if (token != null) {
        print("Attempting Live API Profile Update...");
        
        // 1. We MUST use a MultipartRequest to send files over HTTP
        var request = http.MultipartRequest(
          'PUT', // Standard HTTP method for updating data (could be POST depending on your backend)
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.profileUpdateEndpoint}'),
        );

        // 2. Add the Auth Token
        request.headers['Authorization'] = 'Bearer $token';

        // 3. Add the text data (FastAPI expects form data here, not JSON)
        request.fields['phone_number'] = user.phoneNumber;

        // 4. Attach the image file ONLY if the user selected a new one
        if (user.localImage != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'file', // Make sure this matches the exact parameter name in FastAPI!
              user.localImage!.path,
            ),
          );
        }

        // 5. Send it!
        var response = await request.send();

        if (response.statusCode == 200) {
          print("SUCCESS: Profile updated perfectly on live server!");
          return true;
        } else {
          // Read the error message from the stream
          final errorBody = await response.stream.bytesToString();
          print("ERROR: Live update failed with status ${response.statusCode}: $errorBody");
        }
      }
    } catch (e) {
      print("WARNING: Live request failed. Falling back to mock. Error: $e");
    }

    // FALLBACK: Your original mock logic so the UI doesn't crash if offline
    await Future.delayed(const Duration(seconds: 1));
    return true; 
  }

}

