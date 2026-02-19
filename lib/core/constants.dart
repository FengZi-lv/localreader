/// Application constants
class AppConstants {
  AppConstants._();

  // File storage constants
  static const String mainDirectory = 'LocalReader/';
  static const String tasksFileName = 'tasks.json';

  // Application info
  static const String appVersion = 'v0.1.0';
  static const String appName = 'LocalReader';

  // Window configuration
  static const double defaultWindowWidth = 900;
  static const double defaultWindowHeight = 600;
  static const double minimumWindowWidth = 800;
  static const double minimumWindowHeight = 600;
}

/// Browser configuration
class BrowserConfig {
  final String browserName;
  final String browserPath;

  const BrowserConfig({
    required this.browserName,
    required this.browserPath,
  });

  // Default configurations
  static const BrowserConfig defaultEdge = BrowserConfig(
    browserName: 'msedge',
    browserPath: r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
  );

  static const BrowserConfig defaultChrome = BrowserConfig(
    browserName: 'chrome',
    browserPath: r'C:\Program Files\Google\Chrome\Application\chrome.exe',
  );
}
