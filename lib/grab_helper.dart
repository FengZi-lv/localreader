import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/material.dart';
import 'package:webdriver/sync_io.dart';
import 'package:flutter/services.dart';

class MobileWebDriver extends StatelessWidget {
  final WebViewController controller;

  const MobileWebDriver({Key? key, required this.controller}) : super(key: key);

  static bool get isDesktop => Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  @override
  Widget build(BuildContext context) {
    if (isDesktop) {
      return const SizedBox.shrink();
    }
    return WebViewWidget(
      controller: controller,
    );
  }
}

/// @example
/// ```dart
/// GrabHelper grabHelper = GrabHelper(
///      desktopBrowserName: 'msedge',
///      desktopBrowserPath:
///          r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
///      desktopWebDriverPath:
///          r"C:\Program Files\Microsoft\Edge\Application\msedgedriver.exe");
///
///  await grabHelper.init();
///  Map bookInfo = await grabHelper.grabBookInfo(
///      'https://cn.ttkan.co/novel/chapters/chixinxuntian-qingheyishen');
///  Map catalogue = await grabHelper.grabCatalogue(
///      'https://cn.ttkan.co/novel/chapters/chixinxuntian-qingheyishen');
///  grabHelper.grabArticleByCatalogue(catalogue).forEach((element) {///
///    print(element);
///  });
/// ```
class GrabHelper {
  late WebDriver desktopDriver;
  // WebViewController mobileController = WebViewController();

  String? desktopBrowserName;
  String? desktopBrowserPath;

  late String bookInfoScript;
  late String catalogueScript;
  late String articleScript;

  GrabHelper({this.desktopBrowserName = '', this.desktopBrowserPath = ''});

  Future<void> init() async {
    if (MobileWebDriver.isDesktop) {
      try {
        desktopDriver = createDriver(
            uri: Uri.parse('http://localhost:4444/wd/hub/'),
            desired: {
              'browserName': desktopBrowserName,
              'ms:edgeOptions': {
                'binary': desktopBrowserPath,
              }
            },
            spec: WebDriverSpec.Auto);
      } catch (e) {
        throw Exception('Failed to initialize WebDriver: $e');
      }
    }
  }

  /// 因为flutter的isolate不支持平台通道，所有需要分开初始化脚本
  Future<void> initScript() async {
    bookInfoScript =
        await rootBundle.loadString('lib/scripts/book_info_analyst.js');
    catalogueScript =
        await rootBundle.loadString('lib/scripts/catalogue_analyst.js');
    articleScript =
        await rootBundle.loadString('lib/scripts/article_analyst.js');
  }

  Map<String, dynamic> runScript(String url, String script) {
    script = '''
      try{
        $script
      }catch(e){
        return {
          "error": e.toString()
        }
      }''';
    Map<String, dynamic> result = {};
    String currentUrl = '';

    desktopDriver.get(url);

    // 如果页面刷新，则重新执行脚本
    while (true) {
      if (MobileWebDriver.isDesktop) {
        // 桌面端
        currentUrl = desktopDriver.currentUrl;
        // 防止脚本执行超时
        desktopDriver.timeouts.setScriptTimeout(const Duration(days: 7));
        result = Map<String, dynamic>.from(desktopDriver.execute(script, []));
        if (desktopDriver.currentUrl == currentUrl) {
          break;
        }
        currentUrl = desktopDriver.currentUrl;
      } else {
        // TODO：移动端待实现
        break;
      }
    }
    if (result.containsKey('error')) {
      throw Exception('Script execution error: ${result['error']}');
    }
    return result;
  }

  /// 获取目录
  Future<Map<String, dynamic>> grabCatalogue(String url) async => runScript(url, catalogueScript);

  /// 获取书籍信息
  Future<Map<String, dynamic>> grabBookInfo(String url) async => runScript(url, bookInfoScript);

  /// 获取一篇文章
  Future<Map<String, dynamic>> grabArticle(String url) async => runScript(url, articleScript);

  /// 根据目录获取目录内所有文章
  Stream<Map<String, dynamic>> grabArticleByCatalogue(Map<String, dynamic> catalogue) async* {
    List<Map<String, dynamic>> failedTask = [];

    for (var item in catalogue.keys) {
      Map<String, dynamic> result = {};
      int successCount = 0;
      final urls = catalogue[item] as List?;
      
      if (urls == null) continue;
      
      for (var url in urls) {
        try {
          result = await grabArticle(url.toString());
          if (result.isNotEmpty) break;
        } catch (e) {
          debugPrint('Error grabbing article: $e');
          continue;
        }
      }
      if (result.isEmpty) {
        failedTask.add({item: catalogue[item]});
        yield {
          'success': false,
          'chapter': item,
          'successCount': successCount,
          'failedTask': failedTask,
        };
      } else {
        yield {
          'success': true,
          'chapter': item,
          'result': result['article'],
          'successCount': ++successCount,
          'failedTask': failedTask,
        };
      }
    }
  }

  /// 销毁
  Future<void> dispose() async {
    if (MobileWebDriver.isDesktop) {
      try {
        desktopDriver.quit();
      } catch (e) {
        debugPrint('Error disposing WebDriver: $e');
      }
    }
  }
}
