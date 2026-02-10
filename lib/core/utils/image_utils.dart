import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ImageUtils {
  ImageUtils._();

  // Compress Image
  static Future<File?> compressImage(File file, {int quality = 85}) async {
    try {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) return null;

      // Resize if too large
      img.Image resized = image;
      if (image.width > 1920 || image.height > 1920) {
        resized = img.copyResize(
          image,
          width: image.width > image.height ? 1920 : null,
          height: image.height > image.width ? 1920 : null,
        );
      }

      // Compress
      final compressed = img.encodeJpg(resized, quality: quality);

      // Save to temp
      final tempDir = await getTemporaryDirectory();
      final tempPath = path.join(
        tempDir.path,
        'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      final compressedFile = File(tempPath);
      await compressedFile.writeAsBytes(compressed);

      return compressedFile;
    } catch (e) {
      print('Error compressing image: $e');
      return null;
    }
  }

  // Resize Image
  static Future<File?> resizeImage(
    File file, {
    int? width,
    int? height,
  }) async {
    try {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) return null;

      final resized = img.copyResize(
        image,
        width: width,
        height: height,
      );

      final tempDir = await getTemporaryDirectory();
      final tempPath = path.join(
        tempDir.path,
        'resized_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      
      final resizedFile = File(tempPath);
      await resizedFile.writeAsBytes(img.encodeJpg(resized));

      return resizedFile;
    } catch (e) {
      print('Error resizing image: $e');
      return null;
    }
  }

  // Rotate Image
  static Future<File?> rotateImage(File file, int degrees) async {
    try {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) return null;

      img.Image rotated;
      switch (degrees) {
        case 90:
          rotated = img.copyRotate(image, angle: 90);
          break;
        case 180:
          rotated = img.copyRotate(image, angle: 180);
          break;
        case 270:
          rotated = img.copyRotate(image, angle: 270);
          break;
        default:
          rotated = image;
      }

      final tempDir = await getTemporaryDirectory();
      final tempPath = path.join(
        tempDir.path,
        'rotated_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      
      final rotatedFile = File(tempPath);
      await rotatedFile.writeAsBytes(img.encodeJpg(rotated));

      return rotatedFile;
    } catch (e) {
      print('Error rotating image: $e');
      return null;
    }
  }

  // Get Image Size
  static Future<Map<String, int>?> getImageSize(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) return null;

      return {
        'width': image.width,
        'height': image.height,
      };
    } catch (e) {
      print('Error getting image size: $e');
      return null;
    }
  }

  // Get File Size in MB
  static Future<double> getFileSizeInMB(File file) async {
    final bytes = await file.length();
    return bytes / (1024 * 1024);
  }

  // Delete Temp Files
  static Future<void> deleteTempFiles() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final files = tempDir.listSync();
      
      for (var file in files) {
        if (file is File && file.path.contains('compressed_') || 
            file.path.contains('resized_') || 
            file.path.contains('rotated_')) {
          await file.delete();
        }
      }
    } catch (e) {
      print('Error deleting temp files: $e');
    }
  }

  // Save to Gallery (Optional)
  static Future<bool> saveToGallery(File file) async {
    try {
      // Implementation depends on platform-specific code
      // You can use packages like image_gallery_saver
      return true;
    } catch (e) {
      print('Error saving to gallery: $e');
      return false;
    }
  }
}