import '../database/database_helper.dart';
import '../models/task_model.dart';

abstract class TaskRepository {
  Future<int> addTask(Task task);
  Future<List<Task>> fetchTasks(int userId);
  Future<int> modifyTask(Task task);
  Future<int> removeTask(int id);
}

class SqliteTaskRepository implements TaskRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<int> addTask(Task task) => _dbHelper.insertTask(task);

  @override
  Future<List<Task>> fetchTasks(int userId) => _dbHelper.getTasks(userId);

  @override
  Future<int> modifyTask(Task task) => _dbHelper.updateTask(task);

  @override
  Future<int> removeTask(int id) => _dbHelper.deleteTask(id);
}
