import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/user_controller.dart';
import '../../../data/models/user_model.dart';

class UserView extends GetView<UserController> {
  const UserView({super.key});

  @override
  Widget build(BuildContext context) {
    // Lock orientation to portrait
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Get.back();
            } else {
              Get.offAllNamed('/dashboard');
            }
          },
          tooltip: 'Kembali',
        ),
        title: const Text(
          'User Management',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => controller.fetchUsers(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showUserDialog(context),
        backgroundColor: Colors.blue[700],
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.error.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text(
                  'Error loading users',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  controller.error.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.fetchUsers(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (controller.users.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No users found',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add your first user by tapping the + button',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchUsers(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.users.length,
            itemBuilder: (context, index) {
              final user = controller.users[index];
              return _buildUserCard(context, user);
            },
          ),
        );
      }),
    );
  }

  Widget _buildUserCard(BuildContext context, UserModel user) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue[100],
                  radius: 24,
                  child: Text(
                    user.initials,
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getRoleColor(user.role),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    user.displayRole.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (user.phone != null && user.phone!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      user.phone!,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            if (user.address != null && user.address!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      user.address!,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            // Show kepala toko kios info for frontliner
            if (user.role == 'frontliner' && user.kepalatokokiosId != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.supervisor_account,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Obx(() {
                      final kepala = controller.kepalaTokokios.firstWhereOrNull(
                        (k) => k.id == user.kepalatokokiosId,
                      );
                      return Text(
                        kepala != null
                            ? 'Kepala: ${kepala.name}'
                            : 'Kepala: ID ${user.kepalatokokiosId}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      );
                    }),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () {
                    controller.editUser(user);
                    _showUserDialog(context, isEdit: true);
                  },
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.blue[700],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () {
                    final id = user.id ?? 0;
                    final name = user.name;
                    controller.showDeleteDialog(id, name);
                  },
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Delete'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red[700]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return Colors.red[700]!;
      case 'pimpinan':
        return Colors.purple[700]!;
      case 'frontliner':
        return Colors.blue[700]!;
      case 'kepalabakery':
        return Colors.brown[700]!;
      case 'kepalatokokios':
        return Colors.teal[700]!;
      default:
        return Colors.grey[700]!;
    }
  }

  void _showUserDialog(BuildContext context, {bool isEdit = false}) {
    // Only clear form if it's not edit mode
    if (!isEdit) {
      controller.clearForm();
    }

    // Refresh kepala toko kios data when dialog opens
    controller.fetchKepalaTokokios();

    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
                maxWidth: MediaQuery.of(context).size.width * 0.9,
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Obx(
                              () => Text(
                                controller.isEditMode.value
                                    ? 'Edit User'
                                    : 'Add New User',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Get.back(),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Form(
                        key: controller.formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: controller.nameController,
                              decoration: const InputDecoration(
                                labelText: 'Name *',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(),
                              ),
                              validator: controller.validateName,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: controller.emailController,
                              decoration: const InputDecoration(
                                labelText: 'Email *',
                                prefixIcon: Icon(Icons.email),
                                border: OutlineInputBorder(),
                              ),
                              validator: controller.validateEmail,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: controller.usernameController,
                              decoration: const InputDecoration(
                                labelText: 'Username *',
                                prefixIcon: Icon(Icons.alternate_email),
                                border: OutlineInputBorder(),
                                helperText:
                                    'Username harus unik, hanya huruf, angka, dan underscore',
                              ),
                              validator: controller.validateUsername,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 16),
                            Obx(
                              () => TextFormField(
                                controller: controller.passwordController,
                                decoration: InputDecoration(
                                  labelText:
                                      controller.isEditMode.value
                                          ? 'Password (leave empty to keep current)'
                                          : 'Password *',
                                  prefixIcon: const Icon(Icons.lock),
                                  border: const OutlineInputBorder(),
                                ),
                                validator: controller.validatePassword,
                                obscureText: true,
                                textInputAction: TextInputAction.next,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Obx(
                              () => TextFormField(
                                controller:
                                    controller.confirmPasswordController,
                                decoration: InputDecoration(
                                  labelText:
                                      controller.isEditMode.value
                                          ? 'Confirm Password'
                                          : 'Confirm Password *',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  border: const OutlineInputBorder(),
                                ),
                                validator: controller.validateConfirmPassword,
                                obscureText: true,
                                textInputAction: TextInputAction.next,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: controller.phoneController,
                              decoration: const InputDecoration(
                                labelText: 'Phone *',
                                prefixIcon: Icon(Icons.phone),
                                border: OutlineInputBorder(),
                              ),
                              validator: controller.validatePhone,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: controller.addressController,
                              decoration: const InputDecoration(
                                labelText: 'Address',
                                prefixIcon: Icon(Icons.location_on),
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 2,
                              textInputAction: TextInputAction.newline,
                            ),
                            const SizedBox(height: 16),
                            Obx(
                              () => DropdownButtonFormField<String>(
                                value: controller.selectedRole.value,
                                decoration: const InputDecoration(
                                  labelText: 'Role *',
                                  prefixIcon: Icon(Icons.work),
                                  border: OutlineInputBorder(),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'admin',
                                    child: Text('Admin'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'frontliner',
                                    child: Text('Frontliner'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'kepalabakery',
                                    child: Text('Kepala Bakery'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'kepalatokokios',
                                    child: Text('Kepala Toko Kios'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'pimpinan',
                                    child: Text('Pimpinan'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    controller.selectedRole.value = value;
                                    // Reset kepala toko kios selection when role changes
                                    if (value != 'frontliner') {
                                      controller
                                          .selectedKepalaTokokiosId
                                          .value = null;
                                    }
                                  }
                                },
                              ),
                            ),
                            // Show Kepala Toko Kios dropdown only if role is frontliner
                            Obx(() {
                              if (controller.selectedRole.value !=
                                  'frontliner') {
                                return const SizedBox.shrink();
                              }

                              return Column(
                                children: [
                                  const SizedBox(height: 16),
                                  // Debug section - show kepala toko kios count
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.info_outline,
                                          size: 16,
                                          color: Colors.blue[700],
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Ditemukan ${controller.kepalaTokokios.length} Kepala Toko Kios',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.blue[700],
                                          ),
                                        ),
                                        const Spacer(),
                                        TextButton(
                                          onPressed:
                                              () =>
                                                  controller
                                                      .fetchKepalaTokokios(),
                                          child: const Text(
                                            'Refresh',
                                            style: TextStyle(fontSize: 10),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  DropdownButtonFormField<int>(
                                    value:
                                        controller
                                            .selectedKepalaTokokiosId
                                            .value,
                                    decoration: const InputDecoration(
                                      labelText: 'Kepala Toko Kios *',
                                      prefixIcon: Icon(Icons.person_outline),
                                      border: OutlineInputBorder(),
                                      helperText:
                                          'Pilih kepala toko kios yang membawahi frontliner ini',
                                    ),
                                    items:
                                        controller.kepalaTokokios.map((
                                          kepalaTokokios,
                                        ) {
                                          return DropdownMenuItem<int>(
                                            value: kepalaTokokios.id,
                                            child: Text(kepalaTokokios.name),
                                          );
                                        }).toList(),
                                    onChanged: (value) {
                                      controller
                                          .selectedKepalaTokokiosId
                                          .value = value;
                                    },
                                    validator: (value) {
                                      if (controller.selectedRole.value ==
                                              'frontliner' &&
                                          value == null) {
                                        return 'Kepala Toko Kios is required for frontliner';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              );
                            }),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => Get.back(),
                                    child: const Text('Cancel'),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Obx(
                                    () => ElevatedButton(
                                      onPressed:
                                          controller.isActionLoading.value
                                              ? null
                                              : () => controller.submitForm(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue[700],
                                        foregroundColor: Colors.white,
                                      ),
                                      child:
                                          controller.isActionLoading.value
                                              ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<
                                                        Color
                                                      >(Colors.white),
                                                ),
                                              )
                                              : Obx(
                                                () => Text(
                                                  controller.isEditMode.value
                                                      ? 'Update'
                                                      : 'Add',
                                                ),
                                              ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
