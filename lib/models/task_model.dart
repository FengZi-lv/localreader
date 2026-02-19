import 'book_info.dart';

/// Task status enumeration
enum TaskStatus {
  working,
  done,
  stopped,
}

/// Model representing a download task
class TaskModel {
  final String id;
  final TaskStatus status;
  final int success;
  final int fail;
  final int total;
  final BookInfo bookInfo;

  TaskModel({
    required this.id,
    required this.status,
    required this.success,
    required this.fail,
    required this.total,
    required this.bookInfo,
  });

  factory TaskModel.fromJson(String id, Map<String, dynamic> json) {
    return TaskModel(
      id: id,
      status: _parseStatus(json['status'] as String?),
      success: json['success'] as int? ?? 0,
      fail: json['fail'] as int? ?? 0,
      total: json['total'] as int? ?? 0,
      bookInfo: BookInfo.fromJson(json['bookInfo'] as Map<String, dynamic>? ?? {}),
    );
  }

  static TaskStatus _parseStatus(String? status) {
    switch (status) {
      case 'working':
        return TaskStatus.working;
      case 'done':
        return TaskStatus.done;
      case 'stopped':
      case 'stop':
        return TaskStatus.stopped;
      default:
        return TaskStatus.working;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status.name,
      'success': success,
      'fail': fail,
      'total': total,
      'bookInfo': bookInfo.toJson(),
    };
  }

  double get progress {
    if (total == 0) return 0.0;
    return success / total;
  }

  TaskModel copyWith({
    String? id,
    TaskStatus? status,
    int? success,
    int? fail,
    int? total,
    BookInfo? bookInfo,
  }) {
    return TaskModel(
      id: id ?? this.id,
      status: status ?? this.status,
      success: success ?? this.success,
      fail: fail ?? this.fail,
      total: total ?? this.total,
      bookInfo: bookInfo ?? this.bookInfo,
    );
  }
}
