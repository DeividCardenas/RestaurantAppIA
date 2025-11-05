import 'package:restaurant_app/domain/entities/user.dart';
import 'package:restaurant_app/domain/repositories/i_user_repository.dart';

class CreateUserUseCase {
  final IUserRepository repository;
  CreateUserUseCase(this.repository);

  Future<User> call({
    required String id,
    required String name,
    required String role,
    required String email,
    required String password,
    String? phone,
  }) {
    return repository.createUser(
      id: id,
      name: name,
      role: role,
      email: email,
      password: password,
      phone: phone,
    );
  }
}

class GetAllUsersUseCase {
  final IUserRepository repository;
  GetAllUsersUseCase(this.repository);

  Future<List<User>> call() {
    return repository.getAllUsers();
  }
}

class UpdateUserUseCase {
  final IUserRepository repository;
  UpdateUserUseCase(this.repository);

  Future<User> call({
    required String id,
    String? name,
    String? role,
    String? phone,
  }) {
    return repository.updateUser(id: id, name: name, role: role, phone: phone);
  }
}

class DeleteUserUseCase {
  final IUserRepository repository;
  DeleteUserUseCase(this.repository);

  Future<void> call(String id) {
    return repository.deleteUser(id);
  }
}
