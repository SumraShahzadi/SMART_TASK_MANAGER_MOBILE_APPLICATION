import '../database/database_helper.dart';
import '../models/user_model.dart';

abstract class UserRepository {
  Future<int> register(User user);
  Future<User?> authenticate(String email, String password);
  Future<User?> findByEmail(String email);
}

class SqliteUserRepository implements UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<int> register(User user) => _dbHelper.insertUser(user);

  @override
  Future<User?> authenticate(String email, String password) => _dbHelper.login(email, password);

  @override
  Future<User?> findByEmail(String email) => _dbHelper.getUserByEmail(email);
}
