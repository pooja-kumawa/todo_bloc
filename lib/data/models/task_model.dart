import 'package:equatable/equatable.dart';

class TaskModel extends Equatable {
  final int? id;
  final String title;
  final String description;
  final String dueDate;        // "YYYY-MM-DD"
  final String status;         // "To-Do" | "In Progress" | "Done"
  final int? blockedById;
  final String? blockedByStatus; // blocker ka status (from API)

  const TaskModel({
    this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    this.blockedById,
    this.blockedByStatus,
  });

  // Is task ka blocker "Done" nahi hua → task blocked hai
  bool get isBlocked =>
      blockedById != null && blockedByStatus != 'Done';

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      dueDate: json['due_date'] ?? '',
      status: json['status'] ?? 'To-Do',
      blockedById: json['blocked_by_id'],
      blockedByStatus: json['blocked_by_status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'due_date': dueDate,
      'status': status,
      'blocked_by_id': blockedById,
    };
  }

  TaskModel copyWith({
    int? id,
    String? title,
    String? description,
    String? dueDate,
    String? status,
    int? blockedById,
    bool clearBlockedBy = false,
    String? blockedByStatus,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      blockedById: clearBlockedBy ? null : (blockedById ?? this.blockedById),
      blockedByStatus: blockedByStatus ?? this.blockedByStatus,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, description, dueDate, status, blockedById, blockedByStatus];
}