import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

// Imports
import '../providers/auth_provider.dart';
import '../widgets/input_field.dart';   
import '../widgets/custom_button.dart';
import '../theme/app_colors.dart';     


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  // final _emailController = TextEditingController(text: "test@example.com");
  // final _passController = TextEditingController(text: "password123");
  
  // 1. ADD STATE FOR THE CHECKBOX
  bool _rememberMe = true;

  // 2. CRITICAL: PREVENT MEMORY LEAKS
  @override
  void dispose() {
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    return Scaffold(
      backgroundColor: AppColors.background, 
      body: GestureDetector(
        // Use FocusManager for a faster, smoother keyboard dismiss
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(), 
        child: SingleChildScrollView(
          child: Column(
            children: [
              // --- HEADER ---
              Container(
                height: 300, 
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(top: -50, right: -50, child: Container(width: 200, height: 200, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), shape: BoxShape.circle))),
                    Positioned(bottom: -30, left: -30, child: Container(width: 150, height: 150, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), shape: BoxShape.circle))),
                    const Positioned(
                      left: 30, bottom: 90,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("AttendEase", style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Text("Manage your work life balance\neffortlessly.", style: TextStyle(color: Colors.white70, fontSize: 16)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // --- LOGIN CARD ---
              Transform.translate(
                offset: const Offset(0, -50),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 20, offset: const Offset(0, 10))],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          const Text("Welcome Back", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textMain)),
                          const SizedBox(height: 24),

                          AutofillGroup(
                            child: Column(
                              children: [
                                InputField(
                                  label: "Email Address",
                                  icon: Icons.email_outlined,
                                  controller: _emailController,
                                  // 2. TELL OS THIS IS AN EMAIL
                                  autofillHints: const [AutofillHints.email], 
                                  validator: (value) {
                                    if (value == null || value.isEmpty) return 'Please enter your email';
                                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)) return 'Enter a valid email';
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),
                                
                                InputField(
                                  label: "Password",
                                  icon: Icons.lock_outline,
                                  controller: _passController,
                                  isPassword: true,
                                  // 3. TELL OS THIS IS A PASSWORD
                                  autofillHints: const [AutofillHints.password], 
                                  validator: (value) {
                                    if (value == null || value.isEmpty) return 'Please enter your password';
                                    if (value.length < 6) return 'Password must be 6+ characters';
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          
                          // InputField(
                          //   label: "Email Address",
                          //   icon: Icons.email_outlined,
                          //   controller: _emailController,
                          //   autofillHints: const [AutofillHints.email],
                          //   validator: (value) {
                          //     if (value == null || value.isEmpty) return 'Please enter your email';
                          //    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)) {
                          //       return 'Enter a valid email';
                          //     }
                          //     return null;
                          //   },
                          // ),
                          // const SizedBox(height: 20),
                          
                          // InputField(
                          //   label: "Password",
                          //   icon: Icons.lock_outline,
                          //   controller: _passController,
                          //   isPassword: true,
                          //   autofillHints: const [AutofillHints.password],
                          //   validator: (value) {
                          //     if (value == null || value.isEmpty) return 'Please enter your password';
                          //     if (value.length < 6) return 'Password must be 6+ characters';
                          //     return null;
                          //   },
                          // ),


                          const SizedBox(height: 16),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  SizedBox(
                                    height: 20, 
                                    width: 20, 
                                    child: Checkbox(
                                      value: _rememberMe, // 3. CONNECT TO STATE
                                      onChanged: (v) {
                                        setState(() {
                                          _rememberMe = v ?? false;
                                        });
                                      }, 
                                      activeColor: AppColors.primary, 
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))
                                    )
                                  ),
                                  const SizedBox(width: 8),
                                  const Text("Remember me", style: TextStyle(color: AppColors.textSub, fontSize: 13)),
                                ],
                              ),
                              TextButton(
                                onPressed: () {},
                                child: const Text("Forgot Password?", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // 4. SMART SUBMIT BUTTON
                          CustomButton(
                            text: "Sign In",
                            isLoading: authProvider.isLoading,
                            onPressed: () async {
                              // Stop if form is invalid
                              if (!_formKey.currentState!.validate()) return;
                              
                              // Instantly dismiss keyboard for a snappy feel
                              FocusManager.instance.primaryFocus?.unfocus(); 
                              
                              // Call backend (.trim() ensures no accidental spaces in the email)
                              bool success = await authProvider.login(
                                _emailController.text.trim(), 
                                _passController.text,
                                _rememberMe,
                                
                              );
                              
                              if (!context.mounted) return;

                              if (success) {
                                TextInput.finishAutofillContext();
                                Navigator.of(context).pushReplacementNamed('/home');
                              } else {
                                // SHOW ERROR FEEDBACK
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Invalid email or password. Please try again."),
                                    backgroundColor: AppColors.danger,
                                    behavior: SnackBarBehavior.floating,
                                  )
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              const Text("Don't have an account? Contact HR", style: TextStyle(color: AppColors.textSub, fontSize: 13)),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
