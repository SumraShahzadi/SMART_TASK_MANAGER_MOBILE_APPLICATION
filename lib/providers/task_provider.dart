import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../repositories/task_repository.dart';
import '../screens/notification_service.dart';

class TaskProvider extends ChangeNotifier {
  final TaskRepository taskRepository;
  List<Task> _tasks = [];
  bool _isLoading = false;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;

  TaskProvider({required this.taskRepository});

  Future<void> loadTasks(int userId) async {
    _isLoading = true;
    notifyListeners();

    _tasks = await taskRepository.fetchTasks(userId);

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addTask(Task task, int userId) async {
    task.userId = userId;
    final result = await taskRepository.addTask(task);

    if (result > 0) {
      // Schedule reminder
      final parsedDate = DateTime.tryParse(task.dueDate);
      if (parsedDate != null && task.isCompleted == 0) {
        await NotificationService.scheduleNotification(parsedDate, task.title);
      }
      await loadTasks(userId);
      return true;
    }
    return false;
  }

  Future<bool> updateTask(Task task, int userId) async {
    task.userId = userId;
    final result = await taskRepository.modifyTask(task);

    if (result > 0) {
      // Re-schedule reminder if appropriate
      final parsedDate = DateTime.tryParse(task.dueDate);
      if (parsedDate != null && task.isCompleted == 0) {
        await NotificationService.scheduleNotification(parsedDate, task.title);
      }
      await loadTasks(userId);
      return true;
    }
    return false;
  }

  Future<bool> deleteTask(int taskId, int userId) async {
    final result = await taskRepository.removeTask(taskId);

    if (result > 0) {
      await loadTasks(userId);
      return true;
    }
    return false;
  }

  Future<bool> toggleComplete(Task task, int userId) async {
    task.isCompleted = task.isCompleted == 1 ? 0 : 1;
    final result = await taskRepository.modifyTask(task);

    if (result > 0) {
      await loadTasks(userId);
      return true;
    }
    return false;
  }
}
