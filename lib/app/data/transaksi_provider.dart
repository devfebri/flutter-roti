import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sp_util/sp_util.dart';

class TransaksiProvider {
  String getBaseUrl() {
    final role = SpUtil.getString('role')?.toLowerCase();
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }
    return 'https://webputri.padepokan-it.my.id/api/$role/transaksi';
  }

  String getProdukTransaksiUrl() {
    final role = SpUtil.getString('role')?.toLowerCase();
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }

    return 'https://webputri.padepokan-it.my.id/api/$role/getproduk';
  }

  String getNextKodeTransaksiUrl() {
    final role = SpUtil.getString('role')?.toLowerCase();
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }
    return 'https://webputri.padepokan-it.my.id/api/$role/getnextkodetransaksi';
  }

  Future<List<dynamic>> getTransaksiList() async {
    final token = SpUtil.getString('token'); // Ambil token dari login
    final response = await http.get(
      Uri.parse(getBaseUrl()),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      print('data: ${body['data']}');
      return body['data'] ?? [];
    } else {
      print('Gagal ambil transaksi: ${response.statusCode}');
      print('Body: ${response.body}');
      return [];
    }
  }

  Future<String> getNextKodeTransaksi() async {
    try {
      final token = SpUtil.getString('token');
      print('Getting next kode transaksi from: ${getNextKodeTransaksiUrl()}');
      print('Using token: $token');

      final response = await http.get(
        Uri.parse(getNextKodeTransaksiUrl()),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final kodeTransaksi = body['kode_transaksi'] ?? '';
        print('Extracted kode transaksi: $kodeTransaksi');
        return kodeTransaksi;
      }
      print('Failed to get kode transaksi, returning auto-generated');
      return 'AUTO-GENERATED';
    } catch (e) {
      print('Error in getNextKodeTransaksi: $e');
      return 'AUTO-GENERATED';
    }
  }

  Future<bool> addTransaksi(Map<String, dynamic> data) async {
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
      print('Upload gagal: ${response.statusCode}');
      print('Body: ${response.body}');
      return false;
    }
  }

  Future<bool> updateTransaksi(int id, Map<String, dynamic> data) async {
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
      print('Update gagal: ${response.statusCode}');
      print('Body: ${response.body}');
      return false;
    }
  }

  Future<bool> deleteTransaksi(int id) async {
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

  // Get products available for transaction (from stok_history with available stock)
  Future<List<dynamic>> getProdukTransaksi() async {
    final token = SpUtil.getString('token');
    final response = await http.get(
      Uri.parse(getProdukTransaksiUrl()),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? [];
    } else {
      print('Gagal ambil produk: ${response.statusCode}');
      print('Body: ${response.body}');
      return [];
    }
  }

  Future<bool> checkApiAvailable() async {
    try {
      final response = await http.get(Uri.parse(getBaseUrl()));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Get master data roti for dropdown
  Future<List<dynamic>> getRotiList() async {
    final role = SpUtil.getString('role')?.toLowerCase();
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }

    final token = SpUtil.getString('token');
    final response = await http.get(
      Uri.parse('https://webputri.padepokan-it.my.id/api/$role/getroti'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? [];
    } else {
      print('Gagal ambil roti list: ${response.statusCode}');
      print('Body: ${response.body}');
      return [];
    }
  }

  // Reduce stock after successful transaction
  Future<bool> reduceStok(int rotiId, int jumlah, String keterangan) async {
    final role = SpUtil.getString('role')?.toLowerCase();
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }

    final token = SpUtil.getString('token');
    final response = await http.post(
      Uri.parse('https://webputri.padepokan-it.my.id/api/$role/stok/reduce'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'roti_id': rotiId,
        'jumlah': jumlah,
        'keterangan': keterangan,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      print('Gagal reduce stok: ${response.statusCode}');
      print('Body: ${response.body}');
      return false;
    }
  }
}
