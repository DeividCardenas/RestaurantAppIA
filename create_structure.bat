@echo off
echo 🚀 Creando estructura del proyecto Flutter...

mkdir lib\core
mkdir lib\core\themes
mkdir lib\core\widgets
mkdir lib\core\utils

mkdir lib\data
mkdir lib\data\models
mkdir lib\data\api
mkdir lib\data\repositories

mkdir lib\domain
mkdir lib\domain\entities
mkdir lib\domain\usecases

mkdir lib\features
mkdir lib\features\auth
mkdir lib\features\dashboard
mkdir lib\features\orders
mkdir lib\features\menu
mkdir lib\features\tables
mkdir lib\features\inventory

echo Creando archivos...

type nul > lib\core\constants.dart
type nul > lib\core\themes\app_theme.dart
type nul > lib\core\themes\colors.dart
type nul > lib\core\widgets\loading.dart
type nul > lib\core\widgets\buttons.dart
type nul > lib\core\widgets\dialogs.dart
type nul > lib\core\utils\extensions.dart
type nul > lib\core\utils\validators.dart

type nul > lib\data\models\user.dart
type nul > lib\data\models\order.dart
type nul > lib\data\models\table.dart
type nul > lib\data\models\dish.dart
type nul > lib\data\models\ingredient.dart
type nul > lib\data\models\reservation.dart
type nul > lib\data\models\feedback_analysis.dart
type nul > lib\data\models\stock_analysis.dart
type nul > lib\data\models\inventory_recommendation.dart
type nul > lib\data\models\ai_request_log.dart

type nul > lib\data\api\supabase_api.dart
type nul > lib\data\api\hugging_face_api.dart

type nul > lib\data\repositories\auth_repository.dart
type nul > lib\data\repositories\orders_repository.dart
type nul > lib\data\repositories\menu_repository.dart
type nul > lib\data\repositories\tables_repository.dart
type nul > lib\data\repositories\inventory_repository.dart
type nul > lib\data\repositories\ai_repository.dart

type nul > lib\domain\entities\user.dart
type nul > lib\domain\entities\order.dart

type nul > lib\domain\usecases\auth_usecases.dart
type nul > lib\domain\usecases\orders_usecases.dart
type nul > lib\domain\usecases\menu_usecases.dart
type nul > lib\domain\usecases\tables_usecases.dart
type nul > lib\domain\usecases\inventory_usecases.dart
type nul > lib\domain\usecases\ai_usecases.dart

type nul > lib\features\auth\auth_page.dart
type nul > lib\features\auth\login_form.dart
type nul > lib\features\auth\auth_bloc.dart

type nul > lib\features\dashboard\dashboard_page.dart
type nul > lib\features\dashboard\stats_cards.dart
type nul > lib\features\dashboard\dashboard_bloc.dart

type nul > lib\features\orders\orders_page.dart
type nul > lib\features\orders\order_card.dart
type nul > lib\features\orders\create_order_page.dart
type nul > lib\features\orders\orders_bloc.dart

type nul > lib\features\menu\menu_page.dart
type nul > lib\features\menu\dish_card.dart
type nul > lib\features\menu\menu_bloc.dart

type nul > lib\features\tables\tables_page.dart
type nul > lib\features\tables\table_card.dart
type nul > lib\features\tables\tables_bloc.dart

type nul > lib\features\inventory\inventory_page.dart
type nul > lib\features\inventory\stock_alerts.dart
type nul > lib\features\inventory\inventory_bloc.dart

type nul > lib\main.dart
type nul > lib\app.dart
type nul > lib\injection_container.dart

echo ✅ Estructura creada exitosamente
pause