import 'package:restaurant_app/data/api/supabase_api.dart';

class OrderApi {
  final SupabaseApi supabaseApi;
  OrderApi(this.supabaseApi);

  Future<List<Map<String, dynamic>>> getKitchenQueue(List<String> statuses) async {
    final client = supabaseApi.client;
    // Changed from tables!inner to tables (left join) to include orders without tables
    // Added dishes join to get dish name and price using dish_id
    final query = client
        .from('order_items')
        .select('*, table_id, tables(number), dishes!dish_id(name, price)')
        .inFilter('status', statuses)
        .order('created_at');
    final result = await query;
    return (result as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> updateStatus(String id, String status) async {
    final client = supabaseApi.client;
    final now = DateTime.now().toIso8601String();
    final updateData = <String, dynamic>{'status': status};

    // Si pasa a "en preparación", marcar started_at
    if (status == 'en preparación') {
      updateData['started_at'] = now;
    }
    // Si pasa a "listo", marcar completed_at
    else if (status == 'listo') {
      updateData['completed_at'] = now;
    }

    final data = await client
        .from('order_items')
        .update(updateData)
        .match({'id': id})
        .select('*, table_id, tables(number), dishes!dish_id(name, price)')
        .maybeSingle();
    return data ?? {'id': id, 'status': status};
  }

  Future<Map<String, dynamic>> createItem({String? tableId, required String dishId, required int quantity, required String createdBy, required String status}) async {
    final client = supabaseApi.client;
    final insert = {
      if (tableId != null) 'table_id': tableId,
      'dish_id': dishId,
      'quantity': quantity,
      'status': status,
      'created_by': createdBy,
      'created_at': DateTime.now().toIso8601String(),
    };
    final data = await client.from('order_items').insert(insert).select().maybeSingle();
    return data ?? insert;
  }

  Future<List<Map<String, dynamic>>> getMyItems({required String createdBy, List<String>? statuses}) async {
    final client = supabaseApi.client;
    final base = client.from('order_items').select().eq('created_by', createdBy);
    final query = (statuses != null && statuses.isNotEmpty)
        ? base.inFilter('status', statuses).order('created_at')
        : base.order('created_at');
    final result = await query;
    return (result as List).cast<Map<String, dynamic>>();
  }

  Future<void> deleteItem(String id) async {
    final client = supabaseApi.client;
    await client.from('order_items').delete().eq('id', id);
  }
}
