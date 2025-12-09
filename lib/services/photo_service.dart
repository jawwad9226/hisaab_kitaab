import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:hisaab_kitaab/models/photo.dart';
import 'package:hisaab_kitaab/services/database_service.dart';

class PhotoService {
  final DatabaseService dbService;

  PhotoService(this.dbService);

  Future<String> saveAndCompressPhoto(
    String imagePath, {
    int maxWidth = 1024,
    int maxHeight = 1024,
    int quality = 85,
  }) async {
    final imageFile = File(imagePath);
    final imageData = await imageFile.readAsBytes();
    var image = img.decodeImage(imageData);

    if (image == null) throw Exception('Failed to decode image');

    // Resize if necessary
    if (image.width > maxWidth || image.height > maxHeight) {
      image = img.copyResize(
        image,
        width: maxWidth,
        height: maxHeight,
        interpolation: img.Interpolation.average,
      );
    }

    // Compress and save
    final compressedData = img.encodeJpg(image, quality: quality);
    final appDir = await getApplicationDocumentsDirectory();
    final photoDir = Directory('${appDir.path}/photos');

    if (!await photoDir.exists()) {
      await photoDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final compressedFile = File('${photoDir.path}/photo_$timestamp.jpg');
    await compressedFile.writeAsBytes(compressedData);

    return compressedFile.path;
  }

  Future<String> generateThumbnail(String imagePath, {int size = 200}) async {
    final imageFile = File(imagePath);
    if (!await imageFile.exists()) throw Exception('Image file not found');

    final imageData = await imageFile.readAsBytes();
    var image = img.decodeImage(imageData);

    if (image == null) throw Exception('Failed to decode image');

    // Resize to thumbnail
    image = img.copyResize(image, width: size, height: size);

    // Save thumbnail
    final appDir = await getApplicationDocumentsDirectory();
    final thumbDir = Directory('${appDir.path}/thumbnails');

    if (!await thumbDir.exists()) {
      await thumbDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final thumbFile = File('${thumbDir.path}/thumb_$timestamp.jpg');
    await thumbFile.writeAsBytes(img.encodeJpg(image, quality: 70));

    return thumbFile.path;
  }

  Future<void> savePhoto(Photo photo) async {
    await dbService.addPhoto(photo);
  }

  Future<List<Photo>> getPhotosByTransaction(int transactionId) async {
    return await dbService.getPhotosByTransaction(transactionId);
  }

  Future<void> deletePhoto(int photoId) async {
    final photo = await dbService.getPhotoById(photoId);

    if (photo != null) {
      // Delete local files
      if (photo.localPath.isNotEmpty) {
        await File(photo.localPath).delete().catchError((_) {});
      }

      // Delete from database
      await dbService.deletePhoto(photoId);
    }
  }

  Future<int> getPhotoSize(String filePath) async {
    try {
      return await File(filePath).length();
    } catch (e) {
      return 0;
    }
  }

  Future<void> clearOldPhotos({int daysOld = 30}) async {
    final photoDir = await getApplicationDocumentsDirectory();
    final photosFolder = Directory('${photoDir.path}/photos');

    if (await photosFolder.exists()) {
      final files = photosFolder.listSync();
      final now = DateTime.now();

      for (var file in files) {
        if (file is File) {
          final stat = await file.stat();
          final age = now.difference(stat.modified);

          if (age.inDays > daysOld) {
            await file.delete().catchError((_) {});
          }
        }
      }
    }
  }
}
