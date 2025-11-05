import 'package:equatable/equatable.dart';
import 'package:restaurant_app/core/constants.dart';

class User extends Equatable {
  final String id;
  final String email; // El email lo tomaremos de Supabase Auth
  final String name;  // El nombre vendrá de tu modelo AppUser (tabla profiles)
  final String role;  // El rol vendrá de tu modelo AppUser (tabla profiles)

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
  });

  // Helpers (basados en tu modelo AppUser y AppConstants)
  bool get isManager => role == AppConstants.roleManager;
  bool get isWaiter => role == AppConstants.roleWaiter;
  bool get isCook => role == AppConstants.roleCook;
  bool get isCashier => role == AppConstants.roleCashier;

  @override
  List<Object?> get props => [id, email, name, role];
}