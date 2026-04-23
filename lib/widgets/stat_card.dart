import 'package:flutter/material.dart';
import '../theme/app_colors.dart'; // Import your colors

class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final Color backgroundColor;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface, // Uses your white
        borderRadius: BorderRadius.circular(12),
        // Optional: Add a subtle shadow to match the rest of the app
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03), 
            blurRadius: 8, 
            offset: const Offset(0, 2)
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: backgroundColor, 
              borderRadius: BorderRadius.circular(8)
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            label, 
            style: const TextStyle(
              color: AppColors.textSub, 
              fontSize: 12, 
              fontWeight: FontWeight.w500
            )
          ),
          const SizedBox(height: 4),
          Text(
            value, 
            style: const TextStyle(
              fontWeight: FontWeight.bold, 
              fontSize: 18, 
              color: AppColors.textMain
            )
          ),
        ],
      ),
    );
  }
}