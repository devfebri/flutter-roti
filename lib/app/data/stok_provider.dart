import 'dart:convert';
import 'package:get/get.dart';
import 'package:sp_util/sp_util.dart';
import 'package:http/http.dart' as http;

class StokProvider extends GetConnect {
  String getBaseUrl() {
    return 'https://webputri.padepokan-it.my.id/api';
  }

  String getStokUrl() {
    return '${getBaseUrl()}/roti';
  }

  String getStokHistoryUrl() {
    return '${getBaseUrl()}/stok-history';
  }

  // Get list of products with stock information
  Future<List<dynamic>> getStokList() async {
    try {
      final token = SpUtil.getString('token');
      print("Request: GET ${getStokUrl()}");
      print("Token: $token");

      final response = await http.get(
        Uri.parse(getStokUrl()),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Parsed Data: $data");

        if (data is List) {
          return data;
        } else if (data is Map && data['data'] is List) {
          return data['data'];
        } else if (data is Map && data['roti'] is List) {
          return data['roti'];
        }
        return [];
      } else {
        print('Failed to load stok: ${response.statusCode}');
        print('Response: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error loading stok: $e');
      return [];
    }
  }

  // Alternative method to get stok data from different endpoints
  Future<List<dynamic>> getStokListAlternative() async {
    try {
      final token = SpUtil.getString('token');
      final endpoints = [
        'https://webputri.padepokan-it.my.id/api/roti',
        'https://webputri.padepokan-it.my.id/api/admin/roti',
        'https://webputri.padepokan-it.my.id/api/admin/stok',
        'https://webputri.padepokan-it.my.id/api/stok',
      ];

      for (String endpoint in endpoints) {
        try {
          print("Trying endpoint: $endpoint");

          final response = await http.get(
            Uri.parse(endpoint),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
            },
          );

          print("Endpoint $endpoint - Status: ${response.statusCode}");

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            print("Success with endpoint: $endpoint");
            print("Data: $data");

            if (data is List && data.isNotEmpty) {
              return data;
            } else if (data is Map && data['data'] is List) {
              return data['data'];
            } else if (data is Map && data['roti'] is List) {
              return data['roti'];
            }
          }
        } catch (e) {
          print("Error with endpoint $endpoint: $e");
          continue;
        }
      }

      return [];
    } catch (e) {
      print('Error in getStokListAlternative: $e');
      return [];
    }
  }

  // Add stock to a product
  Future<bool> addStok(int rotiId, int jumlah, String keterangan) async {
    try {
      final token = SpUtil.getString('token');
      final userId = SpUtil.getInt('user_id') ?? 1;

      final data = {
        'jenis_transaksi': 'masuk',
        'jumlah': jumlah,
        'keterangan': keterangan,
        'user_id': userId,
      };

      print("Request: PUT ${getBaseUrl()}/roti/$rotiId/stok");
      print("Data: $data");
      print("Token: $token");

      final response = await http.put(
        Uri.parse('${getBaseUrl()}/roti/$rotiId/stok'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return true;
      } else {
        print('Add stok gagal: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error adding stok: $e');
      return false;
    }
  }

  // Update stock for a product
  Future<bool> updateStok(int rotiId, Map<String, dynamic> data) async {
    try {
      final token = SpUtil.getString('token');
      final userId = SpUtil.getInt('user_id') ?? 1;

      data['user_id'] = userId;

      print("Request: POST ${getBaseUrl()}/stok/$rotiId/update");
      print("Data: $data");
      print("Token: $token");

      final response = await http.post(
        Uri.parse('${getBaseUrl()}/stok/$rotiId/update'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return true;
      } else {
        print('Update stok gagal: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error updating stok: $e');
      return false;
    }
  }

  // Get stock history for a product
  Future<List<dynamic>> getStokHistory(int rotiId) async {
    try {
      final token = SpUtil.getString('token');

      final response = await http.get(
        Uri.parse('${getStokHistoryUrl()}?roti_id=$rotiId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          return data;
        } else if (data is Map && data['data'] is List) {
          return data['data'];
        }
        return [];
      } else {
        print('Failed to load stok history: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error loading stok history: $e');
      return [];
    }
  }

  // Create new product with initial stock
  Future<bool> createProduct(Map<String, dynamic> data) async {
    try {
      final token = SpUtil.getString('token');

      print("Request: POST ${getBaseUrl()}/roti");
      print("Data: $data");

      final response = await http.post(
        Uri.parse('${getBaseUrl()}/roti'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print('Create product gagal: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error creating product: $e');
      return false;
    }
  }

  // Test API connection
  Future<bool> testConnection() async {
    try {
      final token = SpUtil.getString('token');
      print("Testing connection to: ${getBaseUrl()}");
      print("Token: $token");

      final response = await http.get(
        Uri.parse(getBaseUrl()),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print("Test Response Status: ${response.statusCode}");
      print("Test Response Body: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print('Test connection error: $e');
      return false;
    }
  }

  // Get dummy data for testing
  List<dynamic> getDummyStokData() {
    return [
      {
        'id': 1,
        'nama': 'Roti Tawar',
        'harga': 12000,
        'stok': 25,
        'minimal_stok': 10,
        'keterangan': 'Roti tawar putih',
      },
      {
        'id': 2,
        'nama': 'Roti Manis',
        'harga': 8000,
        'stok': 5,
        'minimal_stok': 10,
        'keterangan': 'Roti manis coklat',
      },
      {
        'id': 3,
        'nama': 'Donat',
        'harga': 5000,
        'stok': 0,
        'minimal_stok': 15,
        'keterangan': 'Donat glazed',
      },
      {
        'id': 4,
        'nama': 'Croissant',
        'harga': 15000,
        'stok': 12,
        'minimal_stok': 8,
        'keterangan': 'Croissant butter',
      },
    ];
  }
}
