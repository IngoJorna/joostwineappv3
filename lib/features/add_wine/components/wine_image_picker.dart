import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:joostwineappv3/core/constants/color_constants.dart';

class WineImagePicker extends StatelessWidget {
  final String label;
  final File? imageFile;
  final IconData icon;
  final void Function(File?) onPicked;
  final void Function(String) showError;

  const WineImagePicker({
    super.key,
    required this.label,
    required this.imageFile,
    required this.icon,
    required this.onPicked,
    required this.showError,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () async {
            try {
              final picker = ImagePicker();
              // Show dialog to choose source
              final source = await showDialog<ImageSource>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: const Color(0xFF232323),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: const Text('Add Image', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: Icon(Icons.photo_library, color: Colors.white),
                        title: const Text('Choose from Gallery', style: TextStyle(color: Colors.white)),
                        onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
                        tileColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        hoverColor: Colors.white12,
                      ),
                      SizedBox(height: 8),
                      ListTile(
                        leading: Icon(Icons.camera_alt, color: Colors.white),
                        title: const Text('Take a Photo', style: TextStyle(color: Colors.white)),
                        onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
                        tileColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        hoverColor: Colors.white12,
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cancel', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
              if (source != null) {
                final pickedFile = await picker.pickImage(source: source);
                if (pickedFile != null) {
                  onPicked(File(pickedFile.path));
                }
              }
            } catch (e) {
              showError('Failed to pick image.');
            }
          },
          child: imageFile == null
              ? Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.inputFill(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.white54(context)),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 32, color: AppColors.white54(context)),
                        const SizedBox(height: 8),
                        Text('Add $label Image', style: TextStyle(color: AppColors.white54(context))),
                      ],
                    ),
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(imageFile!, height: 100, fit: BoxFit.cover, width: double.infinity),
                ),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: AppColors.white54(context))),
      ],
    );
  }
}
