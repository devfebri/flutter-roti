import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:sp_util/sp_util.dart';

class RotipoProvider extends GetConnect {
  String getBaseUrl() {
    final role = SpUtil.getString('role')?.toLowerCase();
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }
    return 'https://webputri.padepokan-it.my.id/api/$role/pos';
  }

  String getRawRotiUrl() {
    final role = SpUtil.getString('role')?.toLowerCase();
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }
    return 'https://webputri.padepokan-it.my.id/api/$role/getroti';
  }

  String getNextKodePoUrl() {
    final role = SpUtil.getString('role')?.toLowerCase();
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }
    return 'https://webputri.padepokan-it.my.id/api/$role/getnextkodepo';
  }

  Future<List<dynamic>> getRotiPoList() async {
    final token = SpUtil.getString('token');
    final response = await http.get(
      Uri.parse(getBaseUrl()),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? [];
    }
    return [];
  }

  Future<List<dynamic>> getRawRoti() async {
    final token = SpUtil.getString('token');
    final response = await http.get(
      Uri.parse(getRawRotiUrl()),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? [];
    }
    return [];
  }

  Future<String> getNextKodePo() async {
    try {
      final token = SpUtil.getString('token');
      final response = await http.get(
        Uri.parse(getNextKodePoUrl()),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return body['kode_po'] ?? 'AUTO-GENERATED';
      } else {
        return 'AUTO-GENERATED';
      }
    } catch (e) {
      print('Error in getNextKodePo: $e');
    }
    return 'AUTO-GENERATED';
  }

  Future<bool> accRotiPo(String id) async {
    final token = SpUtil.getString('token');
    final response = await http.post(
      Uri.parse('${getBaseUrl()}/$id/update-status'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'status': 3,
      }), // Status delivery (untuk kompatibilitas dengan existing)
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      print('Gagal ACC: ${response.statusCode}');
      print('Response: ${response.body}');
      return false;
    }
  }

  Future<bool> prosesPo(String id) async {
    final token = SpUtil.getString('token');
    final response = await http.post(
      Uri.parse('${getBaseUrl()}/$id/update-status'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'status': 1}), // Status proses
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      print('Gagal memproses PO: ${response.statusCode}');
      print('Response: ${response.body}');
      return false;
    }
  }

  Future<bool> tolakPo(String id) async {
    final token = SpUtil.getString('token');
    final response = await http.post(
      Uri.parse('${getBaseUrl()}/$id/update-status'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'status': 2}), // Status ditolak
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      print('Gagal menolak PO: ${response.statusCode}');
      print('Response: ${response.body}');
      return false;
    }
  }

  Future<bool> kirimPo(String id) async {
    final token = SpUtil.getString('token');
    final response = await http.post(
      Uri.parse('${getBaseUrl()}/$id/update-status'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'status': 3}), // Status delivery
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      print('Gagal mengirim PO: ${response.statusCode}');
      print('Response: ${response.body}');
      return false;
    }
  }

  Future<bool> selesaiRotiPo(String id) async {
    final token = SpUtil.getString('token');
    final response = await http.post(
      Uri.parse('${getBaseUrl()}/$id/update-status'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'status': 4}), // Status selesai
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      print('Gagal menyelesaikan: ${response.statusCode}');
      print('Response: ${response.body}');
      return false;
    }
  }

  Future<bool> addRotiPo(Map<String, dynamic> data) async {
    final token = SpUtil.getString('token');
    final List<Map<String, dynamic>> rotiItems = [];
    if (data['roti_ids'] != null && data['roti_ids'] is List) {
      final rotiIds = data['roti_ids'] as List<int>;
      final quantities = data['jumlah_pos'] as List<int>;
      for (int i = 0; i < rotiIds.length; i++) {
        rotiItems.add({'roti_id': rotiIds[i], 'jumlah_po': quantities[i]});
      }
    } else {
      rotiItems.add({
        'roti_id': data['roti_id'] ?? 0,
        'jumlah_po': data['jumlah_po'] ?? 0,
      });
    }
    final requestData = {
      'deskripsi': data['deskripsi']?.toString() ?? '',
      'tanggal_order': data['tanggal_order']?.toString() ?? '',
      'roti_items': rotiItems,
    };
    // frontliner_id removed
    final response = await http.post(
      Uri.parse(getBaseUrl()),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(requestData),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      print('Upload gagal: ${response.statusCode}');
      print('Response body: ${response.body}');
      return false;
    }
  }

  Future<bool> updateRotiPo(String id, Map<String, dynamic> data) async {
    final token = SpUtil.getString('token');

    // Prepare roti items for update
    final List<Map<String, dynamic>> rotiItems = [];
    if (data['roti_ids'] != null && data['roti_ids'] is List) {
      final rotiIds = data['roti_ids'] as List<int>;
      final quantities = data['jumlah_pos'] as List<int>;
      for (int i = 0; i < rotiIds.length; i++) {
        rotiItems.add({'roti_id': rotiIds[i], 'jumlah_po': quantities[i]});
      }
    } else {
      rotiItems.add({
        'roti_id': data['roti_id'] ?? 0,
        'jumlah_po': data['jumlah_po'] ?? 0,
      });
    }

    final requestData = {
      'deskripsi': data['deskripsi']?.toString() ?? '',
      'tanggal_order': data['tanggal_order']?.toString() ?? '',
      'roti_items': rotiItems,
    };

    final response = await http.put(
      Uri.parse('${getBaseUrl()}/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(requestData),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Update gagal: ${response.statusCode}');
      print('Response body: ${response.body}');
      return false;
    }
  }

  Future<bool> deleteRotiPo(String id) async {
    final token = SpUtil.getString('token');
    final url = '${getBaseUrl()}/$id';
    print('id po : $id');
    final response = await http.delete(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      print('Provider delete failed: ${response.statusCode}');
      print('Response: ${response.body}');
      return false;
    }
  }
}
