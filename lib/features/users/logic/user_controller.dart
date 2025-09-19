import '../data/user_service.dart';

class UserController {
  final UserService _service = UserService();

  Future<List<dynamic>> fetchUsers() => _service.getUsers();

  Future<void> addUser(
    String name,
    int age,
    String email,
    String password,
  ) async {
    await _service.createUser({
      "name": name,
      "age": age,
      "email": email,
      "password": password,
      "createdAt": DateTime.now().toIso8601String(),
    });
  }

  Future<void> editUser(
    String id,
    String name,
    int age,
    String email,
    String password,
  ) async {
    await _service.updateUser(id, {
      "name": name,
      "age": age,
      "email": email,
      "password": password,
      "createdAt": DateTime.now().toIso8601String(),
    });
  }

  Future<void> removeUser(String id) => _service.deleteUser(id);
}
