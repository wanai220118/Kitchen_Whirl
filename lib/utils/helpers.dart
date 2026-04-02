// lib/utils/helpers.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_image_compress/flutter_image_compress.dart';

class AppHelpers {
  // Generate unique ID
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
  
  // Format time in minutes to readable string
  static String formatTime(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    } else {
      final hours = minutes ~/ 60;
      final mins = minutes % 60;
      if (mins == 0) {
        return '$hours ${hours == 1 ? 'hour' : 'hours'}';
      }
      return '$hours h $mins min';
    }
  }
  
  // Get category icon
  static String getCategoryIcon(String categoryId, List<String> icons) {
    // Simple mapping - you can expand this
    if (categoryId.contains('dessert')) return '🍰';
    if (categoryId.contains('breakfast')) return '🥞';
    if (categoryId.contains('lunch')) return '🥗';
    if (categoryId.contains('dinner')) return '🍽️';
    if (categoryId.contains('snack')) return '🍪';
    if (categoryId.contains('vegetarian')) return '🥦';
    if (categoryId.contains('vegan')) return '🌱';
    return '📝';
  }
  
  // Save image to local storage
  static Future<String?> saveImage(File image, String directoryName) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final directory = Directory(p.join(appDir.path, directoryName));
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final newPath = p.join(directory.path, fileName);

      // Compress image before saving
      final compressedBytes = await FlutterImageCompress.compressWithFile(
        image.absolute.path,
        minWidth: 1280,
        minHeight: 720,
        quality: 80,
        format: CompressFormat.jpeg,
      );

      if (compressedBytes == null) {
        // Fallback to simple copy if compression fails
        await image.copy(newPath);
        return newPath;
      }

      final compressedFile = File(newPath);
      await compressedFile.writeAsBytes(compressedBytes);
      return compressedFile.path;
    } catch (e) {
      debugPrint('Error saving image: $e');
      return null;
    }
  }
  
  // Show confirmation dialog
  static Future<bool> showConfirmDialog(
    BuildContext context,
    String title,
    String content,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}