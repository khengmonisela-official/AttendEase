import 'package:attendease_pro/utils/history_ui_helper.dart';
import 'package:flutter/material.dart';
import '../models/history_item.dart';
import '../theme/app_colors.dart';

class HistoryCard extends StatelessWidget {
  final HistoryItem item;

  const HistoryCard({super.key, required this.item});


  @override
  Widget build(BuildContext context) {
    // 1. Set the indicator color (Green for Attendance, Orange for Leave)
    HistoryUIHelper.getStatusColor(item.status);
    final categoryColor = HistoryUIHelper.getCategoryColor(item);
    final categoryIcon = HistoryUIHelper.getCategoryIcon(item);
    final Color leftBorderColor = categoryColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: leftBorderColor, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03), 
            blurRadius: 4, 
            offset: const Offset(0, 2)
          )
        ],
      ),
      child: Row(
        children: [
          // Icon based on type
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: categoryColor.withValues(alpha: .1),
              //color: item.type == 'Attendance' ? AppColors.primary.withValues(alpha: .1) : AppColors.warning.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(categoryIcon, color: categoryColor, size: 20),
          ),
          const SizedBox(width: 12),
          
          // Text Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title, 
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textMain)
                ),
                Text(
                  "${item.date} • ${item.subtitle}", 
                  style: const TextStyle(color: AppColors.textSub, fontSize: 12)
                ),
              ],
            ),
          ),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: HistoryUIHelper.getStatusColor(item.status).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              item.status,
              style: TextStyle(
                color: HistoryUIHelper.getStatusColor(item.status),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

}

