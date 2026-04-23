// ignore_for_file: avoid_print

import 'dart:io'; 
import 'package:attendease_pro/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; 
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_avatar.dart';
import '../widgets/input_field.dart'; 
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _newProfileImage;
  final _picker = ImagePicker();
  bool _isUploading = false; 

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _positionController;
  late TextEditingController _emailController; 

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    _nameController = TextEditingController(text: user?.name ?? "");
    _phoneController = TextEditingController(text: user?.phoneNumber ?? "");
    _positionController = TextEditingController(text: user?.position ?? "");
    _emailController = TextEditingController(text: user?.email ?? ""); 
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _positionController.dispose();
    _emailController.dispose(); 
    super.dispose();
  }


  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _newProfileImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isUploading = true); 

    // 1. Await the REAL network request instead of a fake delay
    final success = await Provider.of<AuthProvider>(context, listen: false).updateProfile(
      newImage: _newProfileImage,
      // Note: We don't send Name and Position anymore because the backend rejects them anyway!
      newPhone: _phoneController.text, 
    );

    if (!mounted) return;
    setState(() => _isUploading = false); 
    
    // 2. Show dynamic feedback based on the server response
    if (success == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          
          content: Text("Profile Updated Successfully!"),
          backgroundColor: Colors.green,
        )
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to update profile. Please try again."),
          backgroundColor: Colors.red,
        )
      );
    }
  }

  void _logout() {
     showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Log Out"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (c) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text("Log Out", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    // --- ADD THIS PRINT STATEMENT ---
    print("Avatar URL is trying to load: ${user?.avatarUrl}");

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6), 
      appBar: AppBar(
        title: const Text("Edit Profile"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black, 
        automaticallyImplyLeading: false, 
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // --- AVATAR ---
            Center(
              child: CustomAvatar(
                imageUrl: user?.avatarUrl,        
                localFile: _newProfileImage,      
                size: 120.0,                      
                showEditBadge: true,              
                onTap: _pickImage,                
              ),
            ),
            const SizedBox(height: 30),

            // --- READ ONLY FIELDS (Locked by HR) ---
            InputField(
              label: "Full Name",
              controller: _nameController,
              icon: Icons.person_outline,
              isDisabled: true, // <--- LOCKED
            ),
            const SizedBox(height: 16),

                        // --- EDITABLE FIELD ---
            InputField(
              label: "Phone Number",
              controller: _phoneController,
              icon: Icons.phone_outlined,
            ),
            const SizedBox(height: 16),
            
            InputField(
              label: "Email Address",
              controller: _emailController, 
              icon: Icons.email_outlined,
              isDisabled: true, // <--- LOCKED
            ),
            const SizedBox(height: 16),

            InputField(
              label: "Position",
              controller: _positionController,
              icon: Icons.work_outline,
              isDisabled: true, // <--- LOCKED
            ),
            const SizedBox(height: 30),
            
            // --- SAVE BUTTON ---
            CustomButton(
              text: "Save Changes",
              isLoading: _isUploading, 
              onPressed: _saveProfile,
            ),
            
            const SizedBox(height: 16),

            // --- LOGOUT ---
            CustomButton(
              text: "Log Out",
              isGhost: true, 
              onPressed: _logout,
              isLoading: false,
            ),
             const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

