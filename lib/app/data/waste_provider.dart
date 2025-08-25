import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:sp_util/sp_util.dart';

class WasteProvider extends GetConnect {
  String getBaseUrl() {
    final role = SpUtil.getString('role')?.toLowerCase(); // pastikan lowercase
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }
    return 'https://webputri.padepokan-it.my.id/api/$role/waste';
  }

  String getAvailableStokUrl() {
    final role = SpUtil.getString('role')?.toLowerCase(); // pastikan lowercase
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }
    return 'https://webputri.padepokan-it.my.id/api/$role/getavailablestok';
  }

  String getNextKodeWasteUrl() {
    final role = SpUtil.getString('role')?.toLowerCase(); // pastikan lowercase
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }
    return 'https://webputri.padepokan-it.my.id/api/$role/getnextkodewaste';
  }

  Future<List<dynamic>> getWasteList() async {
    final token = SpUtil.getString('token'); // Ambil token dari login
    final response = await http.get(
      Uri.parse(getBaseUrl()),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      // Ambil list dari key 'data', fallback ke [] jika tidak ada
      return body['data'] ?? [];
    }
    return [];
  }

  Future<List<dynamic>> getAvailableStok() async {
    final token = SpUtil.getString('token'); // Ambil token dari login
    final response = await http.get(
      Uri.parse(getAvailableStokUrl()),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? [];
    }
    return [];
  }

  Future<String> getNextKodeWaste() async {
    final token = SpUtil.getString('token'); // Ambil token dari login
    print('Getting next kode waste from: ${getNextKodeWasteUrl()}');
    print('Using token: $token');

    final response = await http.get(
      Uri.parse(getNextKodeWasteUrl()),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final kodeWaste = body['kode_waste'] ?? '';
      print('Extracted kode waste: $kodeWaste');
      return kodeWaste;
    }
    print('Failed to get kode waste, returning empty string');
    return '';
  }

  Future<bool> addWaste(Map<String, dynamic> data) async {
    final token = SpUtil.getString('token'); // Ambil token dari login
    final response = await http.post(
      Uri.parse(getBaseUrl()),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      print('Add waste gagal: ${response.statusCode}');
      print('Response: ${response.body}');
      return false;
    }
  }

  Future<bool> updateWaste(int id, Map<String, dynamic> data) async {
    final token = SpUtil.getString('token'); // Ambil token dari login
    final response = await http.put(
      Uri.parse('${getBaseUrl()}/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Update waste gagal: ${response.statusCode}');
      print('Response: ${response.body}');
      return false;
    }
  }

  Future<bool> deleteWaste(int id) async {
    final token = SpUtil.getString('token'); // Ambil token dari login
    final response = await http.delete(
      Uri.parse('${getBaseUrl()}/$id'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Gagal hapus: ${response.statusCode}');
      print('Response: ${response.body}');
      return false;
    }
  }
}
