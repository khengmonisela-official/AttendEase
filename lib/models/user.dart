// lib/models/user.dart
// ignore_for_file: avoid_print

import 'dart:io';
import '../core/api_constants.dart'; // REQUIRED to get the Base URL

class User {
  final String id; 
  final String name;
  final String email;
  final String position;
  final String phoneNumber;
  final String avatarUrl;
  final File? localImage;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.position,
    required this.phoneNumber,
    required this.avatarUrl,
    this.localImage,
  });

  // Factory to parse FastAPI response safely
  factory User.fromJson(Map<String, dynamic> json) {
    
    // --- X-RAY VISION PRINTS ---
    print("--- PARSING USER JSON ---");
    print("All JSON Keys received: ${json.keys.toList()}");
    print("Raw avatarUrl from JSON: ${json['avatarUrl']}");
    print("Raw avatar_url from JSON: ${json['avatar_url']}");
    // ---------------------------

    String rawAvatar = json['avatarUrl'] ?? json['avatar_url'] ?? json['avatar'] ?? '';
    
    if (rawAvatar.isNotEmpty) {
      if (rawAvatar.startsWith('assets/')) {
        print("WARNING: Python sent the default asset string! Hiding it.");
        rawAvatar = ''; // It clears it here to prevent a crash!
      } else {
        if (rawAvatar.startsWith('tic/')) {
          rawAvatar = '/sta$rawAvatar';
        }
        if (!rawAvatar.startsWith('/') && !rawAvatar.startsWith('http')) {
          rawAvatar = '/$rawAvatar';
        }
        if (rawAvatar.startsWith('/')) {
          rawAvatar = '${ApiConstants.baseUrl}$rawAvatar';
        }
        print("FINAL URL CREATED: $rawAvatar");
      }
    }

    return User(
      id: json['id']?.toString() ?? '0',
      name: json['name'] ?? 'User',
      email: json['email'] ?? '',
      position: json['position'] ?? 'Employee',
      phoneNumber: json['phoneNumber'] ?? json['phone_number'] ?? json['phone'] ?? '', 
      avatarUrl: rawAvatar, 
      localImage: null,
    );
  }

  // Convert to JSON for API Updates
  Map<String, dynamic> toJson() => {
    'name': name,
    'phone_number': phoneNumber,
    'position': position,
    'avatar_url': avatarUrl,
  };

  // Reusable method for state updates
  User copyWith({
    String? name,
    String? position,
    String? phoneNumber,
    String? avatarUrl, 
    File? localImage,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email,
      position: position ?? this.position,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      localImage: localImage ?? this.localImage,
    );
  }
}
