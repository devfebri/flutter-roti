import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sp_util/sp_util.dart';

import '../../../data/stok_provider.dart';

class StokController extends GetxController {
  final StokProvider stokProvider = StokProvider();

  // Observable variables
  var stokList = <dynamic>[].obs;
  var isLoading = false.obs;
  var name = ''.obs;
  var role = ''.obs;

  // Summary variables
  var totalProduk = 0.obs;
  var stokMenipis = 0.obs;
  var stokHabis = 0.obs;

  // Form controllers
  final formKey = GlobalKey<FormState>();
  final namaController = TextEditingController();
  final hargaController = TextEditingController();
  final stokController = TextEditingController();
  final minimalStokController = TextEditingController();
  final keteranganController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    // Load user data
    name.value = SpUtil.getString('name') ?? '';
    role.value = SpUtil.getString('role') ?? '';
    print('StokController initialized');
    print('Name: ${name.value}');
    print('Role: ${role.value}');

    // Load initial data
    getStokList();
  }

  @override
  void onClose() {
    namaController.dispose();
    hargaController.dispose();
    stokController.dispose();
    minimalStokController.dispose();
    keteranganController.dispose();
    super.onClose();
  }

  Future<void> getStokList() async {
    try {
      isLoading.value = true;
      print('Loading stok data...');

      // Try primary method first
      var result = await stokProvider.getStokList();

      // If no data, try alternative endpoints
      if (result.isEmpty) {
        print('Primary endpoint returned empty, trying alternatives...');
        result = await stokProvider.getStokListAlternative();
      }

      // If still no data, use dummy data for testing
      if (result.isEmpty) {
        print('No data from API, using dummy data for testing...');
        result = stokProvider.getDummyStokData();
        Get.snackbar(
          'Info',
          'Menggunakan data contoh (API tidak tersedia)',
          backgroundColor: Colors.blue[100],
          colorText: Colors.blue[800],
        );
      }
      print('Received data: $result');

      // Debug each item
      for (int i = 0; i < result.length && i < 3; i++) {
        print('Item $i: ${result[i]}');
        print('  - nama: ${result[i]['nama']}');
        print(
          '  - harga: ${result[i]['harga']} (type: ${result[i]['harga'].runtimeType})',
        );
        print(
          '  - stok: ${result[i]['stok']} (type: ${result[i]['stok'].runtimeType})',
        );
      }

      stokList.value = result;

      // Calculate summary
      _calculateSummary();

      print('StokList loaded: ${stokList.length} items');

      if (stokList.isNotEmpty && result != stokProvider.getDummyStokData()) {
        Get.snackbar(
          'Success',
          'Data stok berhasil dimuat: ${stokList.length} item',
          backgroundColor: Colors.green[100],
          colorText: Colors.green[800],
        );
      }
    } catch (e) {
      print('Error loading stok: $e');
      // Use dummy data as final fallback
      stokList.value = stokProvider.getDummyStokData();
      _calculateSummary();

      Get.snackbar(
        'Error',
        'API error, menggunakan data contoh: $e',
        backgroundColor: Colors.orange[100],
        colorText: Colors.orange[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _calculateSummary() {
    totalProduk.value = stokList.length;

    stokMenipis.value =
        stokList.where((item) {
          final stok = _parseToInt(item['stok']);
          final minimal = _parseToInt(item['minimal_stok'] ?? 10);
          return stok > 0 && stok <= minimal;
        }).length;

    stokHabis.value =
        stokList.where((item) => _parseToInt(item['stok']) == 0).length;

    print(
      'Summary - Total: ${totalProduk.value}, Menipis: ${stokMenipis.value}, Habis: ${stokHabis.value}',
    );
  }

  // Helper method to safely parse dynamic values to int
  int _parseToInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  // Test API connection
  Future<void> testApiConnection() async {
    try {
      print('Testing API connection...');
      final success = await stokProvider.testConnection();
      if (success) {
        Get.snackbar('Success', 'API connection OK');
      } else {
        Get.snackbar('Error', 'API connection failed');
      }
    } catch (e) {
      print('Test connection error: $e');
      Get.snackbar('Error', 'Connection test failed: $e');
    }
  }

  Future<void> addStok(int rotiId, int jumlah, String keterangan) async {
    try {
      isLoading.value = true;

      final success = await stokProvider.addStok(rotiId, jumlah, keterangan);

      if (success) {
        Get.snackbar(
          'Sukses',
          'Stok berhasil ditambahkan',
          backgroundColor: Colors.green[100],
          colorText: Colors.green[800],
        );
        await getStokList(); // Refresh data
      } else {
        Get.snackbar(
          'Error',
          'Gagal menambahkan stok',
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
        );
      }
    } catch (e) {
      print('Error adding stok: $e');
      Get.snackbar(
        'Error',
        'Terjadi kesalahan saat menambahkan stok',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateStok(int rotiId, int stokBaru) async {
    try {
      isLoading.value = true;

      final success = await stokProvider.updateStok(rotiId, {
        'stok': stokBaru,
        'jenis_transaksi': 'penyesuaian',
        'keterangan': 'Penyesuaian stok oleh admin',
      });

      if (success) {
        Get.snackbar(
          'Sukses',
          'Stok berhasil diupdate',
          backgroundColor: Colors.green[100],
          colorText: Colors.green[800],
        );
        await getStokList(); // Refresh data
      } else {
        Get.snackbar(
          'Error',
          'Gagal mengupdate stok',
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
        );
      }
    } catch (e) {
      print('Error updating stok: $e');
      Get.snackbar(
        'Error',
        'Terjadi kesalahan saat mengupdate stok',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  void showAddStokDialog(BuildContext context, Map<String, dynamic> item) {
    final quantityController = TextEditingController();
    final keteranganController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Tambah Stok - ${item['nama']}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Stok saat ini: ${item['stok']}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah Tambahan',
                    border: OutlineInputBorder(),
                    hintText: 'Masukkan jumlah stok yang ditambahkan',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Jumlah harus diisi';
                    }
                    final jumlah = int.tryParse(value) ?? 0;
                    if (jumlah <= 0) {
                      return 'Jumlah harus lebih dari 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: keteranganController,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan',
                    border: OutlineInputBorder(),
                    hintText: 'Restock, pembelian, dll',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final jumlah = int.tryParse(quantityController.text) ?? 0;
                  if (jumlah > 0) {
                    Navigator.pop(context);
                    await addStok(
                      item['id'],
                      jumlah,
                      keteranganController.text.isEmpty
                          ? 'Penambahan stok'
                          : keteranganController.text,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text(
                  'Tambah',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  void showEditStokDialog(BuildContext context, Map<String, dynamic> item) {
    final stokController = TextEditingController(text: item['stok'].toString());

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Edit Stok - ${item['nama']}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Stok saat ini: ${item['stok']}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: stokController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Stok Baru',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Stok harus diisi';
                    }
                    final stok = int.tryParse(value) ?? -1;
                    if (stok < 0) {
                      return 'Stok tidak boleh negatif';
                    }
                    return null;
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final stokBaru = int.tryParse(stokController.text) ?? 0;
                  Navigator.pop(context);
                  await updateStok(item['id'], stokBaru);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                child: const Text(
                  'Update',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  // Get stock indicator color
  Color getStokColor(int stok, [int? minimal]) {
    if (stok == 0) return Colors.red;
    if (stok <= (minimal ?? 10)) return Colors.orange;
    return Colors.green;
  }

  // Format currency
  String formatCurrency(dynamic amount) {
    if (amount == null) return '0';
    final value = amount is String ? int.tryParse(amount) ?? 0 : amount.toInt();
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}
