import 'dart:io';
import 'package:flutter/material.dart';

class CustomAvatar extends StatelessWidget {
  final String? imageUrl;     // For loading from the database/API
  final File? localFile;      // For showing a newly picked image from gallery
  final double size;          // Size of the avatar
  final bool showEditBadge;   // Whether to show the camera icon
  final VoidCallback? onTap;  // Action when clicked

  const CustomAvatar({
    super.key,
    this.imageUrl,
    this.localFile,
    this.size = 50.0, // Default small size for Dashboard
    this.showEditBadge = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          // --- AVATAR CIRCLE ---
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.grey.shade300, // Default background
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: size > 80 ? 4 : 2),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))
              ],
            ),
            child: ClipOval(
              child: _buildImageContent(),
            ),
          ),
          
          // --- OPTIONAL EDIT BADGE ---
          if (showEditBadge)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.all(size > 80 ? 10 : 6),
                decoration: const BoxDecoration(
                  color: Color(0xFF2563EB), // Primary Blue
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.camera_alt, 
                  color: Colors.white, 
                  size: size > 80 ? 20 : 12
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Logic to determine which image to show
  Widget _buildImageContent() {
    // 1. Show newly picked file if it exists
    if (localFile != null) {
      return Image.file(localFile!, fit: BoxFit.cover);
    }
    
    // 2. Show network image if URL exists
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          // Fallback if URL is broken
          return Icon(Icons.person, size: size * 0.5, color: Colors.grey.shade600);
        },
      );
    }

    // 3. Default state: No image
    return Icon(Icons.person, size: size * 0.5, color: Colors.grey.shade600);
  }
}