import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class StorageService {
  static Future<String> get _localPath async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  static Future<String> savePhoto(String userId, String sourcePath) async {
    final dir = await _localPath;
    final photoDir = Directory('$dir/photos');
    if (!await photoDir.exists()) {
      await photoDir.create(recursive: true);
    }
    final ext = p.extension(sourcePath);
    final destPath = '$dir/photos/${userId}_${DateTime.now().millisecondsSinceEpoch}$ext';
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  static Future<String> getExportDir() async {
    final dir = await _localPath;
    final exportDir = Directory('$dir/exports');
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }
    return exportDir.path;
  }
}
