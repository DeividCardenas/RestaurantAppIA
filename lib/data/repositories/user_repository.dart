import 'package:restaurant_app/data/api/user_api.dart';
import 'package:restaurant_app/data/models/user.dart' as data_model;
import 'package:restaurant_app/domain/entities/user.dart';
import 'package:restaurant_app/domain/repositories/i_user_repository.dart';

class UserRepository implements IUserRepository {
  final UserApi api;
  UserRepository({required this.api});

  @override
  Future<User> createUser({
    required String id,
    required String name,
    required String role,
    required String email,
    required String password,
    String? phone,
  }) async {
    final json = await api.createUser(
      id: id,
      name: name,
      role: role,
      email: email,
      password: password,
      phone: phone,
    );
    final appUser = data_model.AppUser.fromJson(json);
    return User(id: appUser.id, email: appUser.email ?? email, name: appUser.name, role: appUser.role);
  }

  @override
  Future<void> deleteUser(String id) async {
    return api.deleteUser(id);
  }

  @override
  Future<List<User>> getAllUsers() async {
    final list = await api.getAllUsers();
    return list.map((j) {
      final a = data_model.AppUser.fromJson(j);
      return User(id: a.id, email: '', name: a.name, role: a.role);
    }).toList();
  }

  @override
  Future<User> updateUser({required String id, String? name, String? role, String? phone}) async {
    final json = await api.updateUser(id: id, name: name, role: role, phone: phone);
    final a = data_model.AppUser.fromJson(json);
    return User(id: a.id, email: '', name: a.name, role: a.role);
  }
}
