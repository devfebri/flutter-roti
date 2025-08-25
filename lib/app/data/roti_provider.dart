import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:sp_util/sp_util.dart';

class RotiProvider {
  String getBaseUrl() {
    final role = SpUtil.getString('role')?.toLowerCase(); // pastikan lowercase
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }
    return 'https://webputri.padepokan-it.my.id/api/$role/roti';
  }

  Future<List<dynamic>> getRotiList() async {
    final token = SpUtil.getString('token'); // Ambil token dari login
    final response = await http.get(
      Uri.parse(getBaseUrl()),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? [];
    } else {
      print('Gagal ambil roti: ${response.statusCode}');
      print('Body: ${response.body}');
      return [];
    }
  }

  Future<bool> addRoti(Map<String, dynamic> data, {File? imageFile}) async {
    var uri = Uri.parse(getBaseUrl());

    final token = SpUtil.getString('token'); // Ambil token dari login

    var request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    request.fields['nama_roti'] = data['nama_roti'];
    request.fields['harga_roti'] = data['harga_roti'].toString();
    request.fields['rasa_roti'] = data['rasa_roti'];
    request.fields['deskripsi_roti'] = data['deskripsi_roti'];

    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('gambar_roti', imageFile.path),
      );
    }

    // Jangan set Content-Type ke application/json!
    // request.headers['Content-Type'] = 'multipart/form-data'; // Tidak perlu

    var response = await request.send();
    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      print('Upload gagal: ${response.statusCode}');
      return false;
    }
  }

  Future<bool> updateRoti(
    int id,
    Map<String, dynamic> data, {
    File? imageFile,
  }) async {
    final token = SpUtil.getString('token'); // Ambil token dari login
    var uri = Uri.parse('${getBaseUrl()}/$id');
    var request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';
    request.fields['_method'] = 'PUT'; // Laravel RESTful update via POST

    request.fields['nama_roti'] = data['nama_roti'];
    request.fields['harga_roti'] = data['harga_roti'].toString();
    request.fields['rasa_roti'] = data['rasa_roti'];
    request.fields['deskripsi_roti'] = data['deskripsi_roti'];

    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('gambar_roti', imageFile.path),
      );
    }

    var response = await request.send();
    if (response.statusCode == 200) {
      return true;
    } else {
      print('Update gagal: ${response.statusCode}');
      return false;
    }
  }

  Future<bool> deleteRoti(int id) async {
    final token = SpUtil.getString('token'); // Ambil token dari loginR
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

  Future<bool> checkApiAvailable() async {
    try {
      final response = await http.get(Uri.parse(getBaseUrl()));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
