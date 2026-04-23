import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class InputField extends StatefulWidget {
  final String label;
  final IconData? icon;
  final TextEditingController controller;
  final bool isPassword;
  final bool isDisabled;
  final String? Function(String?)? validator;
  final int maxLines;
  final Iterable<String>? autofillHints;

  const InputField({
    super.key,
    required this.label,
    this.icon,
    required this.controller,
    this.isPassword = false,
    this.isDisabled = false,
    this.validator,
    this.maxLines = 1,
    this.autofillHints,
  });

  @override
  State<InputField> createState() => _InputFieldState();
}

class _InputFieldState extends State<InputField> {
  // 1. Create a local state variable for visibility
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    // Start hidden if it's a password field
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textMain,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          // 2. Use the local state here
          obscureText: _obscureText,
          enabled: !widget.isDisabled,
          // If it's a password, we force maxLines to 1 to prevent errors
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          validator: widget.validator,
          autofillHints: widget.autofillHints,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: TextStyle(
            color: widget.isDisabled ? AppColors.textSub : AppColors.textMain,
          ),
          decoration: InputDecoration(
            prefixIcon: widget.icon != null 
                ? Icon(widget.icon, color: widget.isDisabled ? AppColors.textSub : AppColors.primary, size: 20) 
                : null,
            
            // 3. Add the Toggle Icon
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppColors.textSub,
                      size: 20,
                    ),
                    onPressed: widget.isDisabled 
                      ? null 
                      : () => setState(() => _obscureText = !_obscureText),
                  )
                : null,

            filled: true,
            fillColor: widget.isDisabled ? const Color(0xFFF0F0F0) : AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.danger),
            ),
          ),
        ),
      ],
    );
  }
}

