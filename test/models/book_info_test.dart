import 'package:flutter_test/flutter_test.dart';
import 'package:local_reader/models/book_info.dart';

void main() {
  group('BookInfo Model Tests', () {
    test('should create BookInfo from JSON with all fields', () {
      final json = {
        'bookName': 'Test Book',
        'bookAuthor': 'Test Author',
        'bookMainURL': 'https://example.com/book',
        'bookCover': 'https://example.com/cover.jpg',
        'bookDic': '/path/to/book',
      };

      final bookInfo = BookInfo.fromJson(json);

      expect(bookInfo.bookName, equals('Test Book'));
      expect(bookInfo.bookAuthor, equals('Test Author'));
      expect(bookInfo.bookMainURL, equals('https://example.com/book'));
      expect(bookInfo.bookCover, equals('https://example.com/cover.jpg'));
      expect(bookInfo.bookDic, equals('/path/to/book'));
    });

    test('should handle bookCover as List', () {
      final json = {
        'bookName': 'Test Book',
        'bookAuthor': 'Test Author',
        'bookMainURL': 'https://example.com/book',
        'bookCover': ['cover1.jpg', 'cover2.jpg', 'cover3.jpg'],
      };

      final bookInfo = BookInfo.fromJson(json);

      expect(bookInfo.bookCover, equals('cover3.jpg'));
    });

    test('should use defaults for missing fields', () {
      final json = {
        'bookName': 'Test Book',
      };

      final bookInfo = BookInfo.fromJson(json);

      expect(bookInfo.bookName, equals('Test Book'));
      expect(bookInfo.bookAuthor, equals(''));
      expect(bookInfo.bookMainURL, equals(''));
      expect(bookInfo.bookCover, equals(''));
      expect(bookInfo.bookDic, isNull);
    });

    test('should convert to JSON correctly', () {
      final bookInfo = BookInfo(
        bookName: 'Test Book',
        bookAuthor: 'Test Author',
        bookMainURL: 'https://example.com/book',
        bookCover: 'https://example.com/cover.jpg',
        bookDic: '/path/to/book',
      );

      final json = bookInfo.toJson();

      expect(json['bookName'], equals('Test Book'));
      expect(json['bookAuthor'], equals('Test Author'));
      expect(json['bookMainURL'], equals('https://example.com/book'));
      expect(json['bookCover'], equals('https://example.com/cover.jpg'));
      expect(json['bookDic'], equals('/path/to/book'));
    });

    test('should create copy with updated fields', () {
      final original = BookInfo(
        bookName: 'Original Book',
        bookAuthor: 'Original Author',
        bookMainURL: 'https://example.com/original',
        bookCover: 'original_cover.jpg',
      );

      final updated = original.copyWith(
        bookName: 'Updated Book',
        bookCover: 'updated_cover.jpg',
      );

      expect(updated.bookName, equals('Updated Book'));
      expect(updated.bookAuthor, equals('Original Author'));
      expect(updated.bookCover, equals('updated_cover.jpg'));
    });
  });

  group('CatalogueItem Model Tests', () {
    test('should create CatalogueItem from JSON', () {
      final json = {
        'name': 'Chapter 1',
        'url': ['https://example.com/chapter1'],
        'status': 'downloaded',
        'localPath': '/path/to/chapter1',
      };

      final item = CatalogueItem.fromJson(json);

      expect(item.name, equals('Chapter 1'));
      expect(item.url, equals(['https://example.com/chapter1']));
      expect(item.status, equals('downloaded'));
      expect(item.localPath, equals('/path/to/chapter1'));
    });

    test('should handle title field as name', () {
      final json = {
        'title': 'Chapter Title',
        'url': 'https://example.com/chapter',
      };

      final item = CatalogueItem.fromJson(json);

      expect(item.name, equals('Chapter Title'));
    });

    test('should convert single URL string to list', () {
      final json = {
        'name': 'Chapter 1',
        'url': 'https://example.com/chapter1',
      };

      final item = CatalogueItem.fromJson(json);

      expect(item.url, equals(['https://example.com/chapter1']));
    });

    test('should use defaults for missing fields', () {
      final json = {
        'name': 'Chapter 1',
        'url': 'https://example.com/chapter1',
      };

      final item = CatalogueItem.fromJson(json);

      expect(item.status, equals('undownloaded'));
      expect(item.localPath, equals(''));
    });

    test('should convert to JSON correctly', () {
      final item = CatalogueItem(
        name: 'Chapter 1',
        url: ['https://example.com/chapter1'],
        status: 'downloaded',
        localPath: '/path/to/chapter1',
      );

      final json = item.toJson();

      expect(json['name'], equals('Chapter 1'));
      expect(json['url'], equals(['https://example.com/chapter1']));
      expect(json['status'], equals('downloaded'));
      expect(json['localPath'], equals('/path/to/chapter1'));
    });

    test('should create copy with updated fields', () {
      final original = CatalogueItem(
        name: 'Original Chapter',
        url: ['https://example.com/original'],
      );

      final updated = original.copyWith(
        status: 'downloaded',
        localPath: '/path/to/chapter',
      );

      expect(updated.name, equals('Original Chapter'));
      expect(updated.status, equals('downloaded'));
      expect(updated.localPath, equals('/path/to/chapter'));
    });
  });
}
