import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:restaurant_app/data/api/supabase_api.dart';
import 'package:restaurant_app/data/repositories/auth_repository.dart';
import 'package:restaurant_app/domain/repositories/i_auth_repository.dart';
import 'package:restaurant_app/data/api/user_api.dart';
import 'package:restaurant_app/data/repositories/user_repository.dart';
import 'package:restaurant_app/domain/repositories/i_user_repository.dart';
import 'package:restaurant_app/domain/usecases/manager_user_usecases.dart';
import 'package:restaurant_app/domain/usecases/auth_usecases.dart';
import 'package:restaurant_app/features/auth/auth_bloc.dart';
import 'package:restaurant_app/data/api/dish_api.dart';
import 'package:restaurant_app/data/repositories/dish_repository.dart';
import 'package:restaurant_app/domain/repositories/i_dish_repository.dart';
import 'package:restaurant_app/domain/usecases/menu_usecases.dart';
import 'package:restaurant_app/data/api/recipe_api.dart';
import 'package:restaurant_app/data/repositories/recipe_repository.dart';
import 'package:restaurant_app/domain/repositories/i_recipe_repository.dart';
import 'package:restaurant_app/domain/usecases/recipe_usecases.dart';
import 'package:restaurant_app/data/api/table_api.dart';
import 'package:restaurant_app/data/repositories/table_repository.dart';
import 'package:restaurant_app/domain/repositories/i_table_repository.dart';
import 'package:restaurant_app/domain/usecases/table_usecases.dart';
import 'package:restaurant_app/data/api/dish_ingredient_api.dart';
import 'package:restaurant_app/data/repositories/dish_ingredient_repository.dart';
import 'package:restaurant_app/domain/repositories/i_dish_ingredient_repository.dart';
import 'package:restaurant_app/domain/usecases/dish_ingredient_usecases.dart';
import 'package:restaurant_app/data/api/reservation_api.dart';
import 'package:restaurant_app/data/repositories/reservation_repository.dart';
import 'package:restaurant_app/domain/repositories/i_reservation_repository.dart';
import 'package:restaurant_app/domain/usecases/reservation_usecases.dart';
import 'package:restaurant_app/data/api/stock_movement_api.dart';
import 'package:restaurant_app/data/repositories/stock_movement_repository.dart';
import 'package:restaurant_app/domain/repositories/i_stock_movement_repository.dart';
import 'package:restaurant_app/domain/usecases/stock_movement_usecases.dart';
import 'package:restaurant_app/data/api/order_api.dart';
import 'package:restaurant_app/data/repositories/order_repository.dart';
import 'package:restaurant_app/domain/repositories/i_order_repository.dart';
import 'package:restaurant_app/domain/usecases/order_usecases.dart';

// Instancia del Service Locator
final sl = GetIt.instance;

Future<void> init() async {

  // --- Features (BLoCs) ---
  // Factory = Se crea una nueva instancia CADA VEZ que se solicita.
  // Ideal para BLoCs y ViewModels.
  sl.registerFactory(
        () => AuthBloc(
      loginUseCase: sl(),
      checkSessionUseCase: sl(),
      logoutUseCase: sl(),
    ),
  );

  // --- Domain (Use Cases) ---
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => CheckSessionUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  // --- External ---
  // Register external clients first so factories that depend on them can resolve safely.
  sl.registerLazySingleton(() => Supabase.instance.client);

  // --- Data (Repositories & APIs) ---
  sl.registerLazySingleton<IAuthRepository>(
    () => AuthRepository(supabaseApi: sl()),
  );
  sl.registerLazySingleton(() => SupabaseApi(client: sl()));
  // User management for manager
  sl.registerLazySingleton(() => UserApi(client: sl()));
  sl.registerLazySingleton<IUserRepository>(() => UserRepository(api: sl()));
  // Manager user usecases
  sl.registerLazySingleton(() => CreateUserUseCase(sl()));
  sl.registerLazySingleton(() => GetAllUsersUseCase(sl()));
  sl.registerLazySingleton(() => UpdateUserUseCase(sl()));
  sl.registerLazySingleton(() => DeleteUserUseCase(sl()));

  // Dish (Menu) API & repository
  sl.registerLazySingleton(() => DishApi(sl()));
  sl.registerLazySingleton<IDishRepository>(() => DishRepository(sl()));
  // Menu usecases
  sl.registerLazySingleton(() => GetAllDishesUseCase(sl()));
  sl.registerLazySingleton(() => CreateDishUseCase(sl()));
  sl.registerLazySingleton(() => UpdateDishUseCase(sl()));
  sl.registerLazySingleton(() => DeleteDishUseCase(sl()));

  // Recipe API, repository, usecases
  sl.registerLazySingleton(() => RecipeApi(sl()));
  sl.registerLazySingleton<IRecipeRepository>(() => RecipeRepository(sl()));
  sl.registerLazySingleton(() => GetAllRecipesUseCase(sl()));
  sl.registerLazySingleton(() => CreateRecipeUseCase(sl()));
  sl.registerLazySingleton(() => UpdateRecipeUseCase(sl()));
  sl.registerLazySingleton(() => DeleteRecipeUseCase(sl()));

  // Tables API, repository, usecases
  sl.registerLazySingleton(() => TableApi(sl()));
  sl.registerLazySingleton<ITableRepository>(() => TableRepository(sl()));
  sl.registerLazySingleton(() => GetAllTablesUseCase(sl()));
  sl.registerLazySingleton(() => CreateTableUseCase(sl()));
  sl.registerLazySingleton(() => UpdateTableUseCase(sl()));
  sl.registerLazySingleton(() => DeleteTableUseCase(sl()));

  // DishIngredient API, repository, usecases
  sl.registerLazySingleton(() => DishIngredientApi(sl()));
  sl.registerLazySingleton<IDishIngredientRepository>(() => DishIngredientRepository(sl()));
  sl.registerLazySingleton(() => GetAllDishIngredientsUseCase(sl()));
  sl.registerLazySingleton(() => GetDishIngredientsByDishUseCase(sl()));
  sl.registerLazySingleton(() => CreateDishIngredientUseCase(sl()));
  sl.registerLazySingleton(() => UpdateDishIngredientUseCase(sl()));
  sl.registerLazySingleton(() => DeleteDishIngredientUseCase(sl()));

  // Reservations API, repository, usecases
  sl.registerLazySingleton(() => ReservationApi(sl()));
  sl.registerLazySingleton<IReservationRepository>(() => ReservationRepository(sl()));
  sl.registerLazySingleton(() => GetReservationsByTableUseCase(sl()));
  sl.registerLazySingleton(() => CreateReservationUseCase(sl()));
  sl.registerLazySingleton(() => UpdateReservationUseCase(sl()));
  sl.registerLazySingleton(() => DeleteReservationUseCase(sl()));

  // StockMovements (Inventory) API, repository, usecases
  sl.registerLazySingleton(() => StockMovementApi(sl()));
  sl.registerLazySingleton<IStockMovementRepository>(() => StockMovementRepository(sl()));
  sl.registerLazySingleton(() => GetAllStockMovementsUseCase(sl()));
  sl.registerLazySingleton(() => CreateStockMovementUseCase(sl()));
  sl.registerLazySingleton(() => UpdateStockMovementUseCase(sl()));
  sl.registerLazySingleton(() => DeleteStockMovementUseCase(sl()));

  // Orders (Kitchen/KDS)
  sl.registerLazySingleton(() => OrderApi(sl()));
  sl.registerLazySingleton<IOrderRepository>(() => OrderRepository(sl()));
  sl.registerLazySingleton(() => GetKitchenQueueUseCase(sl()));
  sl.registerLazySingleton(() => UpdateOrderStatusUseCase(sl()));
  // Orders (Waiter)
  sl.registerLazySingleton(() => CreateOrderItemUseCase(sl()));
  sl.registerLazySingleton(() => GetMyOrdersUseCase(sl()));
  sl.registerLazySingleton(() => DeleteOrderItemUseCase(sl()));

}