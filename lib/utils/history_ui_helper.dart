import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/history_item.dart';

class HistoryUIHelper {
  // Translate Status to Color
  static Color getStatusColor(String status) {
    switch (status) {
      case 'OnTime': return AppColors.success;
      case 'Late': return AppColors.warning;
      case 'Approved': return AppColors.success;
      case 'Pending': return AppColors.primary;
      case 'Completed': return AppColors.success;
      case 'Early Leaver': return AppColors.warning;
      case 'Rejected': return AppColors.danger;
      default: return AppColors.textSub;
    }
  }

  // Translate Item to Icon
  static IconData getCategoryIcon(HistoryItem item) {
    if (item.type == 'Attendance') {
      return item.title.contains('Completed') ? Icons.logout : Icons.fingerprint;
    }
    if (item.title.contains('Sick')) return Icons.medical_services;
    if (item.title.contains('Annual')) return Icons.beach_access;
    return Icons.event_busy; 
  }

  // Translate Item to Theme Color
  static Color getCategoryColor(HistoryItem item) {
    if (item.type == 'Attendance') return AppColors.primary;
    if (item.title.contains('Sick')) return AppColors.danger;
    if (item.title.contains('Annual')) return AppColors.primary; 
    if (item.title.contains('Special')) return AppColors.secondary;
    return AppColors.warning;
  }
}