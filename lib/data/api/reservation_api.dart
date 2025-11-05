import 'package:restaurant_app/data/api/supabase_api.dart';

class ReservationApi {
  final SupabaseApi client;
  ReservationApi(this.client);

  Future<List<Map<String, dynamic>>> getByTable(String tableId) async {
    try {
      final response = await client.client.from('reservation').select().eq('table_id', tableId);
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      throw Exception('Error fetching reservations by table: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> create({required String tableId, required String customerName, required String reservedAtIso, required int partySize, required String status}) async {
    try {
      final response = await client.client
          .from('reservation')
          .insert({'table_id': tableId, 'customer_name': customerName, 'reserved_at': reservedAtIso, 'party_size': partySize, 'status': status})
          .select()
          .single();
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      throw Exception('Error creating reservation: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> update({required String id, required String tableId, required String customerName, required String reservedAtIso, required int partySize, required String status}) async {
    try {
      final response = await client.client
          .from('reservation')
          .update({'table_id': tableId, 'customer_name': customerName, 'reserved_at': reservedAtIso, 'party_size': partySize, 'status': status})
          .eq('id', id)
          .select()
          .single();
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      try {
        final response = await client.client
            .from('reservation')
            .update({'table_id': tableId, 'customer_name': customerName, 'reserved_at': reservedAtIso, 'party_size': partySize, 'status': status})
            .eq('id_uuid', id)
            .select()
            .single();
        return Map<String, dynamic>.from(response as Map);
      } catch (e2) {
        throw Exception('Error updating reservation: ${e.toString()} / ${e2.toString()}');
      }
    }
  }

  Future<void> delete(String id) async {
    try {
      await client.client.from('reservation').delete().eq('id', id);
    } catch (e) {
      try {
        await client.client.from('reservation').delete().eq('id_uuid', id);
      } catch (e2) {
        throw Exception('Error deleting reservation: ${e.toString()} / ${e2.toString()}');
      }
    }
  }
}
