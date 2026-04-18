import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;

/// Firebase Storage Service
/// Handles file uploads to Firebase Storage
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload Market Logo
  Future<String?> uploadMarketLogo(String marketId, File imageFile) async {
    try {
      final fileName = '${DateTime
          .now()
          .millisecondsSinceEpoch}${path.extension(imageFile.path)}';
      final ref = _storage.ref().child('markets/$marketId/logo/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;

      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading market logo: $e');
      return null;
    }
  }

  /// Upload Market Cover Photo
  Future<String?> uploadMarketCover(String marketId, File imageFile) async {
    try {
      final fileName = '${DateTime
          .now()
          .millisecondsSinceEpoch}${path.extension(imageFile.path)}';
      final ref = _storage.ref().child('markets/$marketId/cover/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;

      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading market cover: $e');
      return null;
    }
  }

  /// Upload Driver License (Front or Back)
  Future<String?> uploadDriverLicense(String driverId,
      File imageFile,
      String side, // 'front' or 'back'
      ) async {
    try {
      final fileName = '${DateTime
          .now()
          .millisecondsSinceEpoch}${path.extension(imageFile.path)}';
      final ref = _storage.ref().child(
          'drivers/$driverId/license/$side/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;

      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading driver license: $e');
      return null;
    }
  }

  /// Upload Driver Car Photo
  Future<String?> uploadDriverCarPhoto(String driverId, File imageFile) async {
    try {
      final fileName = '${DateTime
          .now()
          .millisecondsSinceEpoch}${path.extension(imageFile.path)}';
      final ref = _storage.ref().child('drivers/$driverId/car/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;

      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading car photo: $e');
      return null;
    }
  }

  /// Upload Product Image
  Future<String?> uploadProductImage(String marketId, String productId,
      File imageFile) async {
    try {
      final fileName = '${DateTime
          .now()
          .millisecondsSinceEpoch}${path.extension(imageFile.path)}';
      final ref = _storage.ref().child(
          'markets/$marketId/products/$productId/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;

      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading product image: $e');
      return null;
    }
  }

  /// Upload User Profile Picture
  Future<String?> uploadProfilePicture(String userId, File imageFile) async {
    try {
      final fileName = '${DateTime
          .now()
          .millisecondsSinceEpoch}${path.extension(imageFile.path)}';
      final ref = _storage.ref().child('users/$userId/profile/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;

      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading profile picture: $e');
      return null;
    }
  }

  /// Delete File from Storage
  Future<bool> deleteFile(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      await ref.delete();
      return true;
    } catch (e) {
      print('Error deleting file: $e');
      return false;
    }
  }

  /// Upload with Progress Tracking
  Future<String?> uploadFileWithProgress(String path,
      File file,
      Function(double progress)? onProgress,) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(file);

      // Listen to progress
      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress?.call(progress);
      });

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading file with progress: $e');
      return null;
    }
  }
}
