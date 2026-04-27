import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class TaskProvider extends ChangeNotifier {
  final SharedPreferences _prefs;
  final List<Task> _tasks = [];

  static const String _storageKey = 'taskflow_tasks_v2';
  static const String _themeKey = 'taskflow_theme';

  String _searchQuery = '';
  Priority? _filterPriority;
  Category? _filterCategory;
  bool? _filterCompleted;
  ThemeMode _themeMode = ThemeMode.system;

  TaskProvider(this._prefs) {
    _loadTasks();
    _loadTheme();
  }

  // ─── Getters ───
  List<Task> get allTasks => List.unmodifiable(_tasks);

  ThemeMode get themeMode => _themeMode;

  String get searchQuery => _searchQuery;

  Priority? get filterPriority => _filterPriority;

  Category? get filterCategory => _filterCategory;

  bool? get filterCompleted => _filterCompleted;

  int get completedCount => _tasks.where((t) => t.isCompleted).length;

  int get totalCount => _tasks.length;

  int get overdueCount => _tasks.where((t) => t.isOverdue).length;

  double get progressRate =>
      _tasks.isEmpty ? 0 : completedCount / _tasks.length;

  List<Task> get filteredTasks {
    return _tasks.where((task) {
      final matchSearch = _searchQuery.isEmpty ||
          task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          task.description.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchPriority =
          _filterPriority == null || task.priority == _filterPriority;

      final matchCategory =
          _filterCategory == null || task.category == _filterCategory;

      final matchCompleted =
          _filterCompleted == null || task.isCompleted == _filterCompleted;

      return matchSearch && matchPriority && matchCategory && matchCompleted;
    }).toList()
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }
        return a.priority.index.compareTo(b.priority.index);
      });
  }

  // ─── Actions ───
  void addTask(Task task) {
    _tasks.add(task);
    _saveTasks();
    notifyListeners();
  }

  void updateTask(Task updated) {
    final index = _tasks.indexWhere((t) => t.id == updated.id);
    if (index >= 0) {
      _tasks[index] = updated;
      _saveTasks();
      notifyListeners();
    }
  }

  void toggleTask(String id) {
    final task = _tasks.firstWhere((t) => t.id == id);
    task.isCompleted = !task.isCompleted;
    _saveTasks();
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _saveTasks();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterPriority(Priority? priority) {
    _filterPriority = priority;
    notifyListeners();
  }

  void setFilterCategory(Category? category) {
    _filterCategory = category;
    notifyListeners();
  }

  void setFilterCompleted(bool? completed) {
    _filterCompleted = completed;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _filterPriority = null;
    _filterCategory = null;
    _filterCompleted = null;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode =
    _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _prefs.setString(_themeKey, _themeMode.name);
    notifyListeners();
  }

  // ─── Persistance ───
  Future<void> _saveTasks() async {
    final json = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await _prefs.setString(_storageKey, json);
  }

  void _loadTasks() {
    final json = _prefs.getString(_storageKey);
    if (json != null) {
      final list = jsonDecode(json) as List;
      _tasks.addAll(list.map((e) => Task.fromJson(e)));
      notifyListeners();
    }
  }

  void _loadTheme() {
    final saved = _prefs.getString(_themeKey);
    if (saved != null) {
      _themeMode = ThemeMode.values.firstWhere(
            (m) => m.name == saved,
        orElse: () => ThemeMode.system,
      );
    }
  }
}