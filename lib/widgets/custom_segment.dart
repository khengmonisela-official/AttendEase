import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CustomSegment extends StatelessWidget {
  final List<String> options;      // e.g. ["All", "Attendance", "Leaves"]
  final String currentValue;       // The currently active text
  final Function(String) onValueChanged; // Function to run when tapped

  const CustomSegment({
    super.key,
    required this.options,
    required this.currentValue,
    required this.onValueChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20), // Outer margin
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB), // Light grey track
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: options.map((option) {
          bool isActive = currentValue == option;
          return Expanded(
            child: GestureDetector(
              onTap: () => onValueChanged(option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: isActive 
                      ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 2, offset: const Offset(0, 1))] 
                      : [],
                ),
                alignment: Alignment.center,
                child: Text(
                  option,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: isActive ? AppColors.primary : AppColors.textSub,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}