import 'package:flutter_test/flutter_test.dart';
import 'package:local_reader/models/task_model.dart';
import 'package:local_reader/models/book_info.dart';

void main() {
  group('TaskModel Tests', () {
    test('should create TaskModel from JSON', () {
      final json = {
        'status': 'working',
        'success': 5,
        'fail': 1,
        'total': 10,
        'bookInfo': {
          'bookName': 'Test Book',
          'bookAuthor': 'Test Author',
          'bookMainURL': 'https://example.com/book',
          'bookCover': 'cover.jpg',
        }
      };

      final task = TaskModel.fromJson('task-123', json);

      expect(task.id, equals('task-123'));
      expect(task.status, equals(TaskStatus.working));
      expect(task.success, equals(5));
      expect(task.fail, equals(1));
      expect(task.total, equals(10));
      expect(task.bookInfo.bookName, equals('Test Book'));
    });

    test('should parse different task statuses correctly', () {
      final workingTask = TaskModel.fromJson('1', {'status': 'working'});
      expect(workingTask.status, equals(TaskStatus.working));

      final doneTask = TaskModel.fromJson('2', {'status': 'done'});
      expect(doneTask.status, equals(TaskStatus.done));

      final stoppedTask = TaskModel.fromJson('3', {'status': 'stopped'});
      expect(stoppedTask.status, equals(TaskStatus.stopped));

      final stopTask = TaskModel.fromJson('4', {'status': 'stop'});
      expect(stopTask.status, equals(TaskStatus.stopped));

      final unknownTask = TaskModel.fromJson('5', {'status': 'unknown'});
      expect(unknownTask.status, equals(TaskStatus.working));
    });

    test('should use defaults for missing fields', () {
      final json = {
        'bookInfo': {
          'bookName': 'Test Book',
          'bookAuthor': 'Test Author',
          'bookMainURL': 'https://example.com/book',
          'bookCover': 'cover.jpg',
        }
      };

      final task = TaskModel.fromJson('task-123', json);

      expect(task.success, equals(0));
      expect(task.fail, equals(0));
      expect(task.total, equals(0));
      expect(task.status, equals(TaskStatus.working));
    });

    test('should convert to JSON correctly', () {
      final task = TaskModel(
        id: 'task-123',
        status: TaskStatus.done,
        success: 10,
        fail: 0,
        total: 10,
        bookInfo: BookInfo(
          bookName: 'Test Book',
          bookAuthor: 'Test Author',
          bookMainURL: 'https://example.com/book',
          bookCover: 'cover.jpg',
        ),
      );

      final json = task.toJson();

      expect(json['status'], equals('done'));
      expect(json['success'], equals(10));
      expect(json['fail'], equals(0));
      expect(json['total'], equals(10));
      expect(json['bookInfo']['bookName'], equals('Test Book'));
    });

    test('should calculate progress correctly', () {
      final task1 = TaskModel(
        id: 'task-1',
        status: TaskStatus.working,
        success: 5,
        fail: 0,
        total: 10,
        bookInfo: BookInfo(
          bookName: 'Test Book',
          bookAuthor: 'Test Author',
          bookMainURL: 'https://example.com/book',
          bookCover: 'cover.jpg',
        ),
      );
      expect(task1.progress, equals(0.5));

      final task2 = TaskModel(
        id: 'task-2',
        status: TaskStatus.done,
        success: 10,
        fail: 0,
        total: 10,
        bookInfo: BookInfo(
          bookName: 'Test Book',
          bookAuthor: 'Test Author',
          bookMainURL: 'https://example.com/book',
          bookCover: 'cover.jpg',
        ),
      );
      expect(task2.progress, equals(1.0));

      final task3 = TaskModel(
        id: 'task-3',
        status: TaskStatus.working,
        success: 0,
        fail: 0,
        total: 0,
        bookInfo: BookInfo(
          bookName: 'Test Book',
          bookAuthor: 'Test Author',
          bookMainURL: 'https://example.com/book',
          bookCover: 'cover.jpg',
        ),
      );
      expect(task3.progress, equals(0.0));
    });

    test('should create copy with updated fields', () {
      final original = TaskModel(
        id: 'task-1',
        status: TaskStatus.working,
        success: 5,
        fail: 0,
        total: 10,
        bookInfo: BookInfo(
          bookName: 'Original Book',
          bookAuthor: 'Original Author',
          bookMainURL: 'https://example.com/original',
          bookCover: 'original_cover.jpg',
        ),
      );

      final updated = original.copyWith(
        success: 10,
        status: TaskStatus.done,
      );

      expect(updated.success, equals(10));
      expect(updated.status, equals(TaskStatus.done));
      expect(updated.bookInfo.bookName, equals('Original Book'));
      expect(updated.total, equals(10));
    });
  });
}
