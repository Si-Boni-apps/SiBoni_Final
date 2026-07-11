import '../models/user_model.dart';
import 'database_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._();
  AuthService._();
  factory AuthService() => _instance;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  Future<UserModel> login(String id, String name, String photoPath) async {
    final db = await DatabaseService().database;
    final now = DateTime.now().toIso8601String();

    final existing = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (existing.isNotEmpty) {
      await db.update(
        'users',
        {'photo_path': photoPath, 'name': name},
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      await db.insert('users', {
        'id': id,
        'name': name,
        'photo_path': photoPath,
        'created_at': now,
      });
    }

    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    _currentUser = UserModel.fromMap(result.first);
    return _currentUser!;
  }

  Future<UserModel?> getUser(String id) async {
    final db = await DatabaseService().database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    _currentUser = UserModel.fromMap(result.first);
    return _currentUser;
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await DatabaseService().database;
    final result = await db.query('users', orderBy: 'created_at DESC');
    return result.map((e) => UserModel.fromMap(e)).toList();
  }

  void logout() {
    _currentUser = null;
  }
}
