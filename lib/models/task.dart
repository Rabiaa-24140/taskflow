import 'package:flutter/material.dart';

enum Priority { high, medium, low }

enum Category { work, personal, shopping, health, other }

extension PriorityExtension on Priority {
  String get label {
    switch (this) {
      case Priority.high:
        return 'Haute';
      case Priority.medium:
        return 'Moyenne';
      case Priority.low:
        return 'Basse';
    }
  }

  Color get color {
    switch (this) {
      case Priority.high:
        return const Color(0xFFE53935);
      case Priority.medium:
        return const Color(0xFFFB8C00);
      case Priority.low:
        return const Color(0xFF43A047);
    }
  }
}

extension CategoryExtension on Category {
  String get label {
    switch (this) {
      case Category.work:
        return 'Travail';
      case Category.personal:
        return 'Personnel';
      case Category.shopping:
        return 'Shopping';
      case Category.health:
        return 'Santé';
      case Category.other:
        return 'Autre';
    }
  }

  String get emoji {
    switch (this) {
      case Category.work:
        return '💼';
      case Category.personal:
        return '👤';
      case Category.shopping:
        return '🛒';
      case Category.health:
        return '❤️';
      case Category.other:
        return '📌';
    }
  }
}

class Task {
  final String id;
  String title;
  String description;
  bool isCompleted;
  DateTime createdAt;
  DateTime? dueDate;
  Priority priority;
  Category category;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    required this.createdAt,
    this.dueDate,
    this.priority = Priority.medium,
    this.category = Category.other,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'priority': priority.index,
      'category': category.index,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      priority: Priority.values[json['priority'] ?? 1],
      category: Category.values[json['category'] ?? 4],
    );
  }

  Task copyWith({
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? dueDate,
    Priority? priority,
    Category? category,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      category: category ?? this.category,
    );
  }

  bool get isOverdue =>
      dueDate != null &&
          !isCompleted &&
          dueDate!.isBefore(DateTime.now());
}