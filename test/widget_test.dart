// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:local_reader/main.dart';
import 'package:local_reader/grab_tasks.dart';
import 'package:local_reader/core/constants.dart';

void main() {
  testWidgets('HomePage displays navigation rail', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<GrabTasksHelper>(
            create: (_) => GrabTasksHelper(
              desktopBrowserName: BrowserConfig.defaultEdge.browserName,
              desktopBrowserPath: BrowserConfig.defaultEdge.browserPath,
            ),
          ),
        ],
        child: const MyApp(),
      ),
    );

    // Verify that navigation rail is present
    expect(find.text('书架'), findsWidgets);
    expect(find.text('任务'), findsWidgets);
    expect(find.text('设置'), findsWidgets);

    // Verify that the add button is present
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('Navigation rail switches between pages', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<GrabTasksHelper>(
            create: (_) => GrabTasksHelper(
              desktopBrowserName: BrowserConfig.defaultEdge.browserName,
              desktopBrowserPath: BrowserConfig.defaultEdge.browserPath,
            ),
          ),
        ],
        child: const MyApp(),
      ),
    );

    // Initially should show 书架
    expect(find.text('书架'), findsWidgets);

    // Tap on the settings navigation item
    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();

    // Should show settings page
    expect(find.text('外观'), findsOneWidget);
  });

  testWidgets('GrabTasksHelper initializes with empty tasks', (WidgetTester tester) async {
    final grabTasksHelper = GrabTasksHelper(
      desktopBrowserName: BrowserConfig.defaultEdge.browserName,
      desktopBrowserPath: BrowserConfig.defaultEdge.browserPath,
    );

    expect(grabTasksHelper.tasks, isEmpty);
    expect(grabTasksHelper.desktopBrowserName, equals(BrowserConfig.defaultEdge.browserName));
    expect(grabTasksHelper.desktopBrowserPath, equals(BrowserConfig.defaultEdge.browserPath));
  });
}
