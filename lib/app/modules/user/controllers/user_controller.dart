import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/user_provider.dart';
import '../../../data/models/user_model.dart';

class UserController extends GetxController {
  final UserProvider _userProvider = UserProvider();

  // Observable variables
  final RxList<UserModel> users = <UserModel>[].obs;
  final RxList<UserModel> kepalaTokokios = <UserModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isActionLoading = false.obs;
  final RxString error = ''.obs;

  // Form controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final addressController = TextEditingController();
  final phoneController = TextEditingController();
  final RxString selectedRole = 'frontliner'.obs;
  final RxnInt selectedKepalaTokokiosId = RxnInt(null);

  // Form validation
  final formKey = GlobalKey<FormState>();
  final RxBool isFormValid = false.obs;

  // Edit mode
  final RxBool isEditMode = false.obs;
  final RxInt editingUserId = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
    fetchKepalaTokokios();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    addressController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  // Fetch all users
  Future<void> fetchUsers() async {
    try {
      isLoading.value = true;
      error.value = '';

      final result = await _userProvider.getUsers();
      users.value = result;
    } catch (e) {
      error.value = 'Failed to load users: $e';
      Get.snackbar(
        'Error',
        'Failed to load users',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch kepala toko kios users
  Future<void> fetchKepalaTokokios() async {
    try {
      print('Fetching kepalaTokokios...');
      final result = await _userProvider.getKepalaTokokios();
      print(
        'Received ${result.length} kepalaTokokios: ${result.map((e) => e.name).join(', ')}',
      );
      kepalaTokokios.value = result;
      print('kepalaTokokios list updated: ${kepalaTokokios.length} items');
    } catch (e) {
      print('Failed to load kepala toko kios: $e');
    }
  }

  // Add new user
  Future<void> addUser() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isActionLoading.value = true;

      final userData = {
        'name': nameController.text.trim(),
        'username': usernameController.text.trim(),
        'email': emailController.text.trim(),
        'password': passwordController.text.trim(),
        'password_confirmation': confirmPasswordController.text.trim(),
        'address': addressController.text.trim(),
        'phone': phoneController.text.trim(),
        'role': selectedRole.value,
      };

      // Add kepalatokokios_id if user is frontliner
      if (selectedRole.value == 'frontliner' &&
          selectedKepalaTokokiosId.value != null) {
        userData['kepalatokokios_id'] =
            selectedKepalaTokokiosId.value.toString();
      }

      final success = await _userProvider.addUserFromMap(userData);

      if (success) {
        Get.snackbar(
          'Success',
          'User added successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.1),
          colorText: Colors.green,
        );
        clearForm();
        Get.back();
        fetchUsers();
      } else {
        Get.snackbar(
          'Error',
          'Failed to add user',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add user: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isActionLoading.value = false;
    }
  }

  // Update user
  Future<void> updateUser() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isActionLoading.value = true;

      final userData = {
        'name': nameController.text.trim(),
        'username': usernameController.text.trim(),
        'email': emailController.text.trim(),
        'address': addressController.text.trim(),
        'phone': phoneController.text.trim(),
        'role': selectedRole.value,
      };

      // Add kepalatokokios_id if user is frontliner
      if (selectedRole.value == 'frontliner' &&
          selectedKepalaTokokiosId.value != null) {
        userData['kepalatokokios_id'] =
            selectedKepalaTokokiosId.value.toString();
      }

      // Only include password if it's provided
      if (passwordController.text.trim().isNotEmpty) {
        userData['password'] = passwordController.text.trim();
        userData['password_confirmation'] =
            confirmPasswordController.text.trim();
      }

      final success = await _userProvider.updateUserFromMap(
        editingUserId.value,
        userData,
      );

      if (success) {
        Get.snackbar(
          'Success',
          'User updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.1),
          colorText: Colors.green,
        );
        clearForm();
        Get.back();
        fetchUsers();
      } else {
        Get.snackbar(
          'Error',
          'Failed to update user',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update user: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isActionLoading.value = false;
    }
  }

  // Delete user
  Future<void> deleteUser(int id) async {
    try {
      isActionLoading.value = true;

      final success = await _userProvider.deleteUser(id);

      if (success) {
        Get.snackbar(
          'Success',
          'User deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.1),
          colorText: Colors.green,
        );
        fetchUsers();
      } else {
        Get.snackbar(
          'Error',
          'Failed to delete user',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete user: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isActionLoading.value = false;
    }
  }

  // Show delete confirmation dialog
  void showDeleteDialog(int id, String name) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          Obx(
            () => ElevatedButton(
              onPressed:
                  isActionLoading.value
                      ? null
                      : () {
                        Get.back();
                        deleteUser(id);
                      },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child:
                  isActionLoading.value
                      ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Text('Delete'),
            ),
          ),
        ],
      ),
    );
  }

  // Prepare form for editing
  void editUser(UserModel user) {
    isEditMode.value = true;
    editingUserId.value = user.id ?? 0;

    nameController.text = user.name;
    emailController.text = user.email;
    usernameController.text = user.username ?? '';
    addressController.text = user.address ?? '';
    phoneController.text = user.phone ?? '';
    selectedRole.value = user.role;
    selectedKepalaTokokiosId.value = user.kepalatokokiosId;

    // Clear password fields for editing
    passwordController.clear();
    confirmPasswordController.clear();
  }

  // Clear form
  void clearForm() {
    nameController.clear();
    emailController.clear();
    usernameController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    addressController.clear();
    phoneController.clear();
    selectedRole.value = 'frontliner';
    selectedKepalaTokokiosId.value = null;
    isEditMode.value = false;
    editingUserId.value = 0;
    isFormValid.value = false;
  }

  // Form validation
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (isEditMode.value && (value == null || value.trim().isEmpty)) {
      return null; // Password is optional when editing
    }
    if (!isEditMode.value && (value == null || value.trim().isEmpty)) {
      return 'Password is required';
    }
    if (value != null && value.trim().isNotEmpty && value.trim().length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (isEditMode.value && passwordController.text.trim().isEmpty) {
      return null; // Skip validation if password is empty in edit mode
    }
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone is required';
    }
    if (value.trim().length < 10) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username is required';
    }
    if (value.trim().length < 3) {
      return 'Username must be at least 3 characters';
    }
    // Check if username contains only alphanumeric characters and underscores
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value.trim())) {
      return 'Username can only contain letters, numbers, and underscores';
    }
    return null;
  }

  // Submit form
  void submitForm() {
    if (isEditMode.value) {
      updateUser();
    } else {
      addUser();
    }
  }
}
