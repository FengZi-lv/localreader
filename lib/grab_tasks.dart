import 'package:flutter/foundation.dart' show ChangeNotifier, compute, debugPrint;
import 'package:local_reader/file_util.dart';
import 'package:local_reader/grab_helper.dart';
import 'package:local_reader/core/constants.dart';
import 'package:uuid/uuid.dart';

class GrabTasksHelper extends ChangeNotifier {
  final String? desktopBrowserName;
  final String? desktopBrowserPath;

  GrabTasksHelper({this.desktopBrowserName = '', this.desktopBrowserPath = ''});

  /// 任务列表
  /// Key: taskUUID, Value: task data
  Map<String, dynamic> tasks = {};

  Future<void> initTasks() async {
    try {
      tasks = await FileUtil.readJsonFile(AppConstants.tasksFileName);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading tasks: $e');
      tasks = {};
    }
  }

  /// 添加任务
  /// @param args [bookInfo, grabHelper]
  Future<void> addCatalogueTask(List<dynamic> args) async {
    if (args.length != 2) {
      throw ArgumentError(
        'addCatalogueTask requires exactly 2 arguments: '
        'bookInfo (Map<String, dynamic>) and grabHelper (GrabHelper)'
      );
    }
    
    final bookInfo = args[0] as Map<String, dynamic>;
    final grabHelper = args[1] as GrabHelper;
    
    final taskId = const Uuid().v1();
    final bookName = bookInfo['bookName'] as String? ?? 'Unknown';
    
    try {
      await FileUtil.createDir(bookName);
    } catch (e) {
      debugPrint('Error creating directory: $e');
      return;
    }

    tasks[taskId] = {
      'status': 'working',
      'success': 0,
      'fail': 0,
      'total': 0,
      'bookInfo': bookInfo
    };
    notifyListeners();

    try {
      await grabHelper.init();
      final result = await grabHelper.grabCatalogue(bookInfo['bookMainURL'] as String);
      await grabHelper.dispose();

      tasks[taskId]?['status'] = 'done';
      tasks[taskId]?['total'] = result.length;
      tasks[taskId]?['bookInfo']['bookCatalogue'] =
          result.map((key, value) => MapEntry(key, {
                'name': value['title'],
                'url': value['url'],
                'status': 'undownloaded',
                'localPath': ''
              }));
      notifyListeners();
    } catch (e) {
      debugPrint('Error in addCatalogueTask: $e');
      tasks[taskId]?['status'] = 'stopped';
      notifyListeners();
    }
  }

  /// 异步添加目录任务
  Future<void> addCatalogueTaskAsync(Map<String, dynamic> bookInfo) async {
    try {
      final grabHelper = GrabHelper(
        desktopBrowserName: desktopBrowserName,
        desktopBrowserPath: desktopBrowserPath,
      );
      await grabHelper.initScript();
      await compute(addCatalogueTask, [bookInfo, grabHelper]);
    } catch (e) {
      debugPrint('Error in addCatalogueTaskAsync: $e');
    }
  }

  Future<void> addChapterTask(String taskId) async {
    // TODO: Implement chapter download functionality
    // This should iterate through catalogue items and download each chapter
  }
}
