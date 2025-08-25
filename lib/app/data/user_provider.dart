import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:sp_util/sp_util.dart';
import 'models/user_model.dart';

class UserProvider extends GetConnect {
  @override
  String get baseUrl => 'https://webputri.padepokan-it.my.id/api';

  // Get all users
  Future<List<UserModel>> getUsers() async {
    try {
      final token = SpUtil.getString('token');
      print('Fetching users from: $baseUrl/user');
      print('Token: $token');

      final headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

      // Add token only if it exists
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.get(
        Uri.parse('$baseUrl/user'),
        headers: headers,
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> usersData =
            body is List ? body : body['data'] ?? [];
        return usersData.map((json) => UserModel.fromJson(json)).toList();
      } else {
        print('HTTP Error: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to load users: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getUsers: $e');
      return [];
    }
  }

  // Get user by ID
  Future<UserModel?> getUserById(int id) async {
    try {
      final token = SpUtil.getString('token');
      final response = await http.get(
        Uri.parse('$baseUrl/user/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return UserModel.fromJson(body['data'] ?? body);
      } else {
        return null;
      }
    } catch (e) {
      print('Error in getUserById: $e');
      return null;
    }
  }

  // Add new user
  Future<bool> addUser(UserModel user, String password) async {
    try {
      final token = SpUtil.getString('token');
      final userData = user.toCreateJson(password: password);

      print('Creating user with data: $userData');

      final headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

      // Add token only if it exists
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.post(
        Uri.parse('$baseUrl/user'),
        headers: headers,
        body: jsonEncode(userData),
      );

      print('Create user response status: ${response.statusCode}');
      print('Create user response body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        return true;
      } else {
        print('Failed to add user: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error in addUser: $e');
      return false;
    }
  }

  // Add new user with Map (backward compatibility)
  Future<bool> addUserFromMap(Map<String, dynamic> data) async {
    try {
      final token = SpUtil.getString('token');
      final response = await http.post(
        Uri.parse('$baseUrl/user'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return true;
      } else {
        print('Failed to add user: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error in addUser: $e');
      return false;
    }
  }

  // Update user
  Future<bool> updateUser(int id, UserModel user, {String? password}) async {
    try {
      final token = SpUtil.getString('token');
      final userData = user.toJson();

      // Add password if provided
      if (password != null && password.isNotEmpty) {
        userData['password'] = password;
      }

      final headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

      // Add token only if it exists
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.put(
        Uri.parse('$baseUrl/user/$id'),
        headers: headers,
        body: jsonEncode(userData),
      );

      print('Update user response status: ${response.statusCode}');
      print('Update user response body: ${response.body}');

      if (response.statusCode == 200) {
        return true;
      } else {
        print('Failed to update user: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error in updateUser: $e');
      return false;
    }
  }

  // Update user with Map (backward compatibility)
  Future<bool> updateUserFromMap(int id, Map<String, dynamic> data) async {
    try {
      final token = SpUtil.getString('token');
      final response = await http.put(
        Uri.parse('$baseUrl/user/$id'),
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
        print('Failed to update user: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error in updateUser: $e');
      return false;
    }
  }

  // Delete user
  Future<bool> deleteUser(int id) async {
    try {
      final token = SpUtil.getString('token');

      final headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

      // Add token only if it exists
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/user/$id'),
        headers: headers,
      );

      print('Delete user response status: ${response.statusCode}');
      print('Delete user response body: ${response.body}');

      if (response.statusCode == 200) {
        return true;
      } else {
        print('Failed to delete user: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error in deleteUser: $e');
      return false;
    }
  }

  // Get Kepala Toko Kios list untuk dropdown
  Future<List<UserModel>> getKepalaTokokios() async {
    try {
      final token = SpUtil.getString('token');
      print('Fetching Kepala Toko Kios from: $baseUrl/kepalatokokios');
      print('Token: $token');

      final headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

      // Add token only if it exists
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.get(
        Uri.parse('$baseUrl/kepalatokokios'),
        headers: headers,
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> kepalaTokokiosData = body['data'] ?? [];
        return kepalaTokokiosData
            .map((json) => UserModel.fromJson(json))
            .toList();
      } else {
        print('HTTP Error: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error in getKepalaTokokios: $e');
      return [];
    }
  }
}
