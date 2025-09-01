import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:sp_util/sp_util.dart';

class LaporanProviderFixed extends GetConnect {
  String getBaseUrl() {
    final role = SpUtil.getString('role')?.toLowerCase();
    if (role == null || role.isEmpty) {
      throw Exception('Role tidak ditemukan di local storage');
    }
    return 'https://webputri.padepokan-it.my.id/api/$role';
  }

  Future<Map<String, dynamic>> getWasteReport({
    required String periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final token = SpUtil.getString('token');

    final queryParams = <String, String>{
      'periode': periode,
      if (tanggalMulai != null) 'tanggal_mulai': tanggalMulai,
      if (tanggalSelesai != null) 'tanggal_selesai': tanggalSelesai,
    };

    final uri = Uri.parse(
      '${getBaseUrl()}/laporan/waste',
    ).replace(queryParameters: queryParams);

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? {};
    } else {
      print('Error getting waste report: ${response.statusCode}');
      print('Response body: ${response.body}');
      print('Request URL: $uri');
      throw Exception(
        'Gagal mengambil laporan waste: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> getPurchaseOrderReport({
    required String periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final token = SpUtil.getString('token');

    final queryParams = <String, String>{
      'periode': periode,
      if (tanggalMulai != null) 'tanggal_mulai': tanggalMulai,
      if (tanggalSelesai != null) 'tanggal_selesai': tanggalSelesai,
    };

    final uri = Uri.parse(
      '${getBaseUrl()}/laporan/purchase-order',
    ).replace(queryParameters: queryParams);

    print('=== PO Report Debug ===');
    print('URL: $uri');
    print('Token: ${token?.substring(0, 20)}...');
    print('Query Params: $queryParams');

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final data = body['data'] ?? {};

      // Debug: print data types
      print('=== Data Types Debug ===');
      if (data['po_list'] != null && data['po_list'] is List) {
        final poList = data['po_list'] as List;
        if (poList.isNotEmpty) {
          final firstPo = poList.first;
          print('First PO data types:');
          firstPo.forEach((key, value) {
            print('  $key: ${value.runtimeType} = $value');
          });
        }
      }

      if (data['summary'] != null) {
        final summary = data['summary'] as Map;
        print('Summary data types:');
        summary.forEach((key, value) {
          print('  $key: ${value.runtimeType} = $value');
        });
      }

      return data;
    } else {
      print('Error getting PO report: ${response.statusCode}');
      print('Response body: ${response.body}');
      print('Request URL: $uri');
      throw Exception(
        'Gagal mengambil laporan PO: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> getPenjualanReport({
    required String periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final token = SpUtil.getString('token');

    final bodyData = <String, String>{
      'periode': periode,
      if (tanggalMulai != null) 'tanggal_mulai': tanggalMulai,
      if (tanggalSelesai != null) 'tanggal_selesai': tanggalSelesai,
    };

    final uri = Uri.parse(
      '${getBaseUrl()}/laporan/penjualan',
    );

    print('=== Penjualan Report Debug ===');
    print('URL: $uri');
    print('Token: ${token?.substring(0, 20)}...');
    print('Body Data: $bodyData');

    final response = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token', 
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(bodyData),
    );

    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? {};
    } else {
      print('Error getting penjualan report: ${response.statusCode}');
      print('Response body: ${response.body}');
      throw Exception(
        'Gagal mengambil laporan penjualan: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> getPenjualanTertinggiReport({
    required String periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final token = SpUtil.getString('token');

    final queryParams = <String, String>{
      'periode': periode,
      if (tanggalMulai != null) 'tanggal_mulai': tanggalMulai,
      if (tanggalSelesai != null) 'tanggal_selesai': tanggalSelesai,
    };

    final uri = Uri.parse(
      '${getBaseUrl()}/laporan/penjualan-tertinggi',
    ).replace(queryParameters: queryParams);

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? {};
    } else {
      throw Exception(
        'Gagal mengambil laporan penjualan tertinggi: ${response.statusCode}',
      );
    }
  }

  Future<Map<String, dynamic>> getPenjualanTerendahReport({
    required String periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final token = SpUtil.getString('token');

    final queryParams = <String, String>{
      'periode': periode,
      if (tanggalMulai != null) 'tanggal_mulai': tanggalMulai,
      if (tanggalSelesai != null) 'tanggal_selesai': tanggalSelesai,
    };

    final uri = Uri.parse(
      '${getBaseUrl()}/laporan/penjualan-terendah',
    ).replace(queryParameters: queryParams);

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? {};
    } else {
      throw Exception(
        'Gagal mengambil laporan penjualan terendah: ${response.statusCode}',
      );
    }
  }

  Future<Map<String, dynamic>> debugPurchaseOrder() async {
    final token = SpUtil.getString('token');

    final uri = Uri.parse('${getBaseUrl()}/laporan/debug-po');

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    print('Debug PO Status: ${response.statusCode}');
    print('Debug PO Response: ${response.body}');

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body;
    } else {
      throw Exception(
        'Debug PO failed: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final token = SpUtil.getString('token');

    final response = await http.get(
      Uri.parse('${getBaseUrl()}/laporan/dashboard-stats'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? {};
    } else {
      throw Exception(
        'Gagal mengambil dashboard stats: ${response.statusCode}',
      );
    }
  }

  Future<String> downloadPenjualanPdf({
    required String periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final token = SpUtil.getString('token');

    final queryParams = <String, String>{
      'periode': periode,
      if (tanggalMulai != null) 'tanggal_mulai': tanggalMulai,
      if (tanggalSelesai != null) 'tanggal_selesai': tanggalSelesai,
      if (token != null)
        'token': token, // Tambahkan token sebagai query parameter
    };

    // Gunakan route public tanpa role prefix
    final uri = Uri.parse(
      'https://webputri.padepokan-it.my.id/api/laporan/penjualan/pdf',
    ).replace(queryParameters: queryParams);

    print('Download PDF URL: $uri');

    // Return URL string untuk dibuka di browser
    return uri.toString();
  }

  Future<String> downloadWastePdf({
    required String periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final token = SpUtil.getString('token');

    final queryParams = <String, String>{
      'periode': periode,
      if (tanggalMulai != null) 'tanggal_mulai': tanggalMulai,
      if (tanggalSelesai != null) 'tanggal_selesai': tanggalSelesai,
      if (token != null) 'token': token,
    };

    // Gunakan route public tanpa role prefix
    final uri = Uri.parse(
      'https://webputri.padepokan-it.my.id/api/laporan/waste/pdf',
    ).replace(queryParameters: queryParams);

    print('Download Waste PDF URL: $uri');

    return uri.toString();
  }

  Future<String> downloadPurchaseOrderPdf({
    required String periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final token = SpUtil.getString('token');

    final queryParams = <String, String>{
      'periode': periode,
      if (tanggalMulai != null) 'tanggal_mulai': tanggalMulai,
      if (tanggalSelesai != null) 'tanggal_selesai': tanggalSelesai,
      if (token != null) 'token': token,
    };

    // Gunakan route public tanpa role prefix
    final uri = Uri.parse(
      'https://webputri.padepokan-it.my.id/api/laporan/purchase-order/pdf',
    ).replace(queryParameters: queryParams);

    print('Download Purchase Order PDF URL: $uri');

    return uri.toString();
  }

  Future<String> downloadPenjualanTertinggiPdf({
    required String periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final token = SpUtil.getString('token');

    final queryParams = <String, String>{
      'periode': periode,
      if (tanggalMulai != null) 'tanggal_mulai': tanggalMulai,
      if (tanggalSelesai != null) 'tanggal_selesai': tanggalSelesai,
      if (token != null) 'token': token,
    };

    final uri = Uri.parse(
      'https://webputri.padepokan-it.my.id/api/laporan/penjualan-tertinggi/pdf',
    ).replace(queryParameters: queryParams);

    print('Download Penjualan Tertinggi PDF URL: $uri');

    return uri.toString();
  }

  Future<String> downloadPenjualanTerendahPdf({
    required String periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final token = SpUtil.getString('token');

    final queryParams = <String, String>{
      'periode': periode,
      if (tanggalMulai != null) 'tanggal_mulai': tanggalMulai,
      if (tanggalSelesai != null) 'tanggal_selesai': tanggalSelesai,
      if (token != null) 'token': token,
    };

    final uri = Uri.parse(
      'https://webputri.padepokan-it.my.id/api/laporan/penjualan-terendah/pdf',
    ).replace(queryParameters: queryParams);

    print('Download Penjualan Terendah PDF URL: $uri');

    return uri.toString();
  }
}
