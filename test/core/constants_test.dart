import 'package:flutter_test/flutter_test.dart';
import 'package:local_reader/core/constants.dart';

void main() {
  group('AppConstants Tests', () {
    test('should have correct file storage constants', () {
      expect(AppConstants.mainDirectory, equals('LocalReader/'));
      expect(AppConstants.tasksFileName, equals('tasks.json'));
    });

    test('should have correct application info', () {
      expect(AppConstants.appVersion, equals('v0.1.0'));
      expect(AppConstants.appName, equals('LocalReader'));
    });

    test('should have correct window configuration', () {
      expect(AppConstants.defaultWindowWidth, equals(900));
      expect(AppConstants.defaultWindowHeight, equals(600));
      expect(AppConstants.minimumWindowWidth, equals(800));
      expect(AppConstants.minimumWindowHeight, equals(600));
    });
  });

  group('BrowserConfig Tests', () {
    test('should have default Edge configuration', () {
      expect(BrowserConfig.defaultEdge.browserName, equals('msedge'));
      expect(BrowserConfig.defaultEdge.browserPath,
          contains('Microsoft\\Edge\\Application\\msedge.exe'));
    });

    test('should have default Chrome configuration', () {
      expect(BrowserConfig.defaultChrome.browserName, equals('chrome'));
      expect(BrowserConfig.defaultChrome.browserPath,
          contains('Google\\Chrome\\Application\\chrome.exe'));
    });

    test('should create custom browser configuration', () {
      const customConfig = BrowserConfig(
        browserName: 'firefox',
        browserPath: '/path/to/firefox',
      );

      expect(customConfig.browserName, equals('firefox'));
      expect(customConfig.browserPath, equals('/path/to/firefox'));
    });
  });
}
