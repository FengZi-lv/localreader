import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'core/constants.dart';

class FileUtil {
  static Future<Directory> _getAppDocPath() async =>
      await getApplicationDocumentsDirectory();

  static String get mainDir => AppConstants.mainDirectory;

  static Future<void> createMainDir(String pathSegment) async {
    try {
      final docPath = await _getAppDocPath();
      String fullPath = path.join(docPath.path, mainDir, pathSegment);
      Directory dir = Directory(fullPath);
      if (await dir.exists()) {
        return;
      }
      await dir.create(recursive: true);
    } catch (e) {
      throw FileSystemException('Failed to create directory: $pathSegment', e.toString());
    }
  }

  /// 创建文件夹
  static Future<void> createDir(String pathSegment) async {
    try {
      await createMainDir(mainDir);
      final docPath = await _getAppDocPath();
      String fullPath = path.join(docPath.path, mainDir, pathSegment);
      Directory dir = Directory(fullPath);
      if (await dir.exists()) {
        return;
      }
      await dir.create(recursive: true);
    } catch (e) {
      throw FileSystemException('Failed to create directory: $pathSegment', e.toString());
    }
  }

  /// 删除文件夹
  static Future<void> deleteDir(String pathSegment) async {
    try {
      await createMainDir(mainDir);
      final docPath = await _getAppDocPath();
      String fullPath = path.join(docPath.path, mainDir, pathSegment);
      Directory dir = Directory(fullPath);
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (e) {
      throw FileSystemException('Failed to delete directory: $pathSegment', e.toString());
    }
  }

  /// 写入文件，如果文件不存在则创建
  static Future<void> writeFile(String pathSegment, String content) async {
    try {
      await createMainDir(mainDir);
      final docPath = await _getAppDocPath();
      String fullPath = path.join(docPath.path, mainDir, pathSegment);
      File file = File(fullPath);
      if (!await file.exists()) {
        await file.create(recursive: true);
      }
      await file.writeAsString(content);
    } catch (e) {
      throw FileSystemException('Failed to write file: $pathSegment', e.toString());
    }
  }

  /// 读取文件
  static Future<String> readFile(String pathSegment) async {
    try {
      final docPath = await _getAppDocPath();
      String fullPath = path.join(docPath.path, mainDir, pathSegment);
      File file = File(fullPath);
      if (!await file.exists()) {
        await writeFile(pathSegment, '');
        return '';
      }
      return await file.readAsString();
    } catch (e) {
      throw FileSystemException('Failed to read file: $pathSegment', e.toString());
    }
  }

  /// 读取JSON文件
  static Future<Map<String, dynamic>> readJsonFile(String pathSegment) async {
    try {
      final content = await readFile(pathSegment);
      if (content.isEmpty) {
        return {};
      }
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (e) {
      throw FormatException('Failed to parse JSON file: $pathSegment', e.toString());
    }
  }

  /// 写入JSON文件
  static Future<void> writeJsonFile(
      String pathSegment, Map<String, dynamic> content) async {
    await writeFile(pathSegment, jsonEncode(content));
  }

  /// 删除文件
  static Future<void> deleteFile(String pathSegment) async {
    try {
      final docPath = await _getAppDocPath();
      String fullPath = path.join(docPath.path, mainDir, pathSegment);
      File file = File(fullPath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw FileSystemException('Failed to delete file: $pathSegment', e.toString());
    }
  }
}
