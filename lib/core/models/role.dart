import 'package:restaurant_app/core/constants.dart';

enum Role { gerente, cocinero, mesero, caja }

extension RoleX on Role {
  String get value {
    switch (this) {
      case Role.gerente:
        return AppConstants.roleManager;
      case Role.cocinero:
        return AppConstants.roleCook;
      case Role.mesero:
        return AppConstants.roleWaiter;
      case Role.caja:
        return AppConstants.roleCashier;
    }
  }

  String get label {
    switch (this) {
      case Role.gerente:
        return 'Gerente';
      case Role.cocinero:
        return 'Cocinero';
      case Role.mesero:
        return 'Mesero';
      case Role.caja:
        return 'Caja';
    }
  }
}

Role roleFromString(String s) {
  switch (s) {
    case AppConstants.roleManager:
      return Role.gerente;
    case AppConstants.roleCook:
      return Role.cocinero;
    case AppConstants.roleWaiter:
      return Role.mesero;
    case AppConstants.roleCashier:
      return Role.caja;
    default:
      return Role.mesero; // fallback
  }
}
