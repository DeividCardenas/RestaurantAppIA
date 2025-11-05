import 'package:restaurant_app/data/api/supabase_api.dart';

class TableApi {
  final SupabaseApi client;
  TableApi(this.client);

  Future<List<Map<String, dynamic>>> getAll() async {
    try {
      final response = await client.client.from('tables').select();
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      throw Exception('Error fetching tables: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> create({String? id, required String code, required int capacity, required String status}) async {
    final number = int.tryParse(code);
    if (number == null) {
      throw Exception('El número de mesa debe ser numérico');
    }
    final payload = <String, dynamic>{
      'number': number,
      'capacity': capacity,
      'status': status,
    };
    if (id != null) payload['id'] = id;
    try {
      final response = await client.client.from('tables').insert(payload).select().single();
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      throw Exception('Error creating table: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> update({required String id, required String code, required int capacity, required String status}) async {
    final number = int.tryParse(code);
    if (number == null) {
      throw Exception('El número de mesa debe ser numérico');
    }
    try {
      final response = await client.client.from('tables').update({
        'number': number,
        'capacity': capacity,
        'status': status,
      }).eq('id', id).select().single();
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      try {
        final response = await client.client.from('tables').update({
          'number': number,
          'capacity': capacity,
          'status': status,
        }).eq('id_uuid', id).select().single();
        return Map<String, dynamic>.from(response as Map);
      } catch (e2) {
        throw Exception('Error updating table: ${e.toString()} / ${e2.toString()}');
      }
    }
  }

  Future<void> delete(String id) async {
    try {
      await client.client.from('tables').delete().eq('id', id);
    } catch (e) {
      try {
        await client.client.from('tables').delete().eq('id_uuid', id);
      } catch (e2) {
        throw Exception('Error deleting table: ${e.toString()} / ${e2.toString()}');
      }
    }
  }
}
