// lib/core/api_constants.dart

class ApiConstants {
  // Use this for local testing (Android Emulator uses 10.0.2.2 instead of localhost)
  // static const String baseUrl = 'http://10.0.2.2:8000'; 
  
  // When you are ready for the cloud, comment out the line above and uncomment this one:
  static const String baseUrl = 'https://attendease-backend-oit9.onrender.com';

  static const String loginEndpoint = '/auth/login';
  static const String leaveRequestEndpoint = '/leave/request';
  static const String historyEndpoint = '/history/all';
  
  static const String leaveBalancesEndpoint = '/leave/balances';
  static const String leaveHistoryEndpoint = '/leave/history';
  
  static const String attendanceHistoryEndpoint = '/attendance/history';
  static const String checkInEndpoint = '/attendance/check-in';
  static const String profileUpdateEndpoint = '/auth/profile'; 
  static const String meEndpoint = '/auth/me';
  

}