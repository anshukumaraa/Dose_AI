import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../utils/permission_utils.dart';
import '../utils/image_utils.dart';

class CameraService {
  CameraService._();

  static final CameraService instance = CameraService._();

  final ImagePicker _picker = ImagePicker();

  // Take Photo
  Future<File?> takePhoto() async {
    try {
      // Check camera permission
      final hasPermission = await PermissionUtils.hasCameraPermission();
      if (!hasPermission) {
        final granted = await PermissionUtils.requestCameraPermission();
        if (!granted) {
          throw Exception('Camera permission denied');
        }
      }

      // Pick image from camera
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (photo == null) return null;

      final file = File(photo.path);

      // Compress image
      final compressedFile = await ImageUtils.compressImage(file);
      
      return compressedFile ?? file;
    } catch (e) {
      print('Error taking photo: $e');
      return null;
    }
  }

  // Pick Image from Gallery
  Future<File?> pickFromGallery() async {
    try {
      // Check storage permission
      final hasPermission = await PermissionUtils.hasStoragePermission();
      if (!hasPermission) {
        final granted = await PermissionUtils.requestStoragePermission();
        if (!granted) {
          throw Exception('Storage permission denied');
        }
      }

      // Pick image from gallery
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return null;

      final file = File(image.path);

      // Compress image
      final compressedFile = await ImageUtils.compressImage(file);
      
      return compressedFile ?? file;
    } catch (e) {
      print('Error picking from gallery: $e');
      return null;
    }
  }

  // Pick Multiple Images
  Future<List<File>> pickMultipleImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: 85,
      );

      final List<File> files = [];
      for (var image in images) {
        final file = File(image.path);
        final compressedFile = await ImageUtils.compressImage(file);
        files.add(compressedFile ?? file);
      }

      return files;
    } catch (e) {
      print('Error picking multiple images: $e');
      return [];
    }
  }

  // Show Image Source Selection
  Future<File?> showImageSourceSelection() async {
    // This would typically show a bottom sheet or dialog
    // For now, we'll just use camera as default
    return await takePhoto();
  }
}