import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'dart:io';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/urls/urls.dart';
import '../../../../../core/utils/utils.dart';
import '../../../../../core/services/storage_service/storage_service.dart';

class CreatePostDialog extends StatefulWidget {
  final Function(String title, String content) onPostCreated;

  const CreatePostDialog({super.key, required this.onPostCreated});

  @override
  State<CreatePostDialog> createState() => _CreatePostDialogState();
}

class _CreatePostDialogState extends State<CreatePostDialog> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final List<XFile> selectedImages = [];
  final ImagePicker _imagePicker = ImagePicker();
  bool isLoading = false;

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          selectedImages.addAll(images);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick images');
    }
  }

  Future<void> _publishPost() async {
    if (titleController.text.isEmpty && contentController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter title or content');
      return;
    }

    setState(() => isLoading = true);

    try {
      final storageService = StorageService();
      final authToken = storageService.authToken;

      if (authToken == null || authToken.isEmpty) {
        Get.snackbar('Error', 'Authentication token not found');
        return;
      }

      // Create FormData
      final formData = FormData();

      // Add images if selected
      if (selectedImages.isNotEmpty) {
        for (int i = 0; i < selectedImages.length; i++) {
          final multipartFile = await MultipartFile.fromFile(
            selectedImages[i].path,
            filename: selectedImages[i].name,
          );
          formData.files.add(MapEntry('files', multipartFile));
        }
      }

      // Add other fields
      formData.fields.addAll([
        MapEntry('title', titleController.text),
        MapEntry('textContent', contentController.text),
        MapEntry('dateTime', DateTime.now().toIso8601String()),
      ]);

      // Make request
      final dio = Dio();
      final response = await dio.post(
        '${Urls.baseUrl}/post',
        data: formData,
        options: Options(headers: {'Authorization': authToken}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        widget.onPostCreated(titleController.text, contentController.text);
        Get.back();
        Get.snackbar('Success', 'Post created successfully');
      } else {
        Get.snackbar('Error', 'Failed to create post');
      }
    } catch (e) {
      Get.snackbar('Error', 'Error creating post: ${e.toString()}');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ---------- Header ----------
            Row(
              children: [
                Image.asset(
                  'assets/images/splash/appLogo.png',
                  height: 40,
                  color: AppColors.secondaryColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Create New Post',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Post to your team',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text(
                    'Close',
                    style: TextStyle(
                      color: AppColors.secondaryColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// ---------- Title Field ----------
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                hintText: 'Post Title',
                hintStyle: TextStyle(color: Colors.grey[400]),
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.secondaryColor),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// ---------- Content Field ----------
            TextField(
              controller: contentController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Write something for your team...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.secondaryColor),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),

            const SizedBox(height: 20),

            /// ---------- Media Section ----------
            const Text(
              'Add media (Image)',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 12),

            /// ---------- Choose Image Button ----------
            OutlinedButton(
              onPressed: _pickImages,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.secondaryColor, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
              ),
              child: Text(
                'Choose Image',
                style: TextStyle(
                  color: AppColors.secondaryColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 12),

            /// ---------- Selected Images Preview ----------
            if (selectedImages.isNotEmpty)
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: selectedImages.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(selectedImages[index].path),
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedImages.removeAt(index);
                                });
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 16),

            /// ---------- Visibility ----------
            Text(
              'Visibility: Team',
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),

            const SizedBox(height: 20),

            /// ---------- Buttons ----------
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                /// Cancel Button
                Utils.primaryButton(
                  context: context,
                  title: 'Cancel',
                  textColor: Colors.black87,
                  backgroundColor: Colors.grey[200]!,
                  height: 48.h,
                  width: 110.w,
                  radius: 12.r,
                  onTap: () {
                    Get.back();
                  },
                ),

                SizedBox(width: 12.w),

                /// Publish Button
                Utils.primaryButton(
                  context: context,
                  title: isLoading ? 'Publishing...' : 'Publish',
                  backgroundColor: AppColors.secondaryColor,
                  height: 48.h,
                  width: 110.w,
                  radius: 12.r,
                  onTap: isLoading ? null : _publishPost,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
