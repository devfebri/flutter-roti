import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/stok_controller.dart';

class StokView extends GetView<StokController> {
  const StokView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        title: const Text('Manajemen Stok'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.wifi),
            onPressed: () => controller.testApiConnection(),
            tooltip: 'Test API',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.getStokList(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Stock summary cards
            _buildStockSummary(),
            const SizedBox(height: 20),
            // Stock list
            Expanded(child: _buildStockList()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProductDialog(context),
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildStockSummary() {
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: _buildSummaryCard(
              title: 'Total Produk',
              value: controller.totalProduk.value.toString(),
              icon: Icons.inventory,
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildSummaryCard(
              title: 'Stok Menipis',
              value: controller.stokMenipis.value.toString(),
              icon: Icons.warning,
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildSummaryCard(
              title: 'Habis',
              value: controller.stokHabis.value.toString(),
              icon: Icons.remove_circle,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: color.withOpacity(0.8)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStockList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.stokList.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'Tidak ada data produk',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tekan tombol refresh atau test API',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => controller.testApiConnection(),
                    icon: const Icon(Icons.wifi),
                    label: const Text('Test API'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () => controller.getStokList(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        itemCount: controller.stokList.length,
        itemBuilder: (context, index) {
          final item = controller.stokList[index];
          return _buildStockItem(item);
        },
      );
    });
  }

  Widget _buildStockItem(Map<String, dynamic> item) {
    // Debug: print item structure
    print('=== STOK ITEM DEBUG ===');
    print('Item data: $item');

    // Safely parse stok and minimal to integers
    final stok = _parseToInt(item['stok']);
    final minimal =
        item['minimal_stok'] != null ? _parseToInt(item['minimal_stok']) : 10;
    final harga = _parseToInt(item['harga']);

    print('Parsed values:');
    print('  - stok: $stok');
    print('  - minimal: $minimal');
    print('  - harga: $harga');
    print('  - nama: ${_getNamaProduct(item)}');
    print('======================');

    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (stok == 0) {
      statusColor = Colors.red;
      statusText = 'HABIS';
      statusIcon = Icons.remove_circle;
    } else if (stok <= minimal) {
      statusColor = Colors.orange;
      statusText = 'MENIPIS';
      statusIcon = Icons.warning;
    } else {
      statusColor = Colors.green;
      statusText = 'AMAN';
      statusIcon = Icons.check_circle;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.bakery_dining, color: statusColor, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getNamaProduct(item),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getHargaDisplay(item, harga),
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Min: $minimal',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Stok: $stok',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'add':
                    controller.showAddStokDialog(Get.context!, item);
                    break;
                  case 'edit':
                    controller.showEditStokDialog(Get.context!, item);
                    break;
                }
              },
              itemBuilder:
                  (context) => [
                    const PopupMenuItem(
                      value: 'add',
                      child: Row(
                        children: [
                          Icon(Icons.add),
                          SizedBox(width: 8),
                          Text('Tambah Stok'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit),
                          SizedBox(width: 8),
                          Text('Edit Stok'),
                        ],
                      ),
                    ),
                  ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddProductDialog(BuildContext context) {
    final namaController = TextEditingController();
    final hargaController = TextEditingController();
    final stokController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Tambah Produk Baru'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Produk',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: hargaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga',
                    border: OutlineInputBorder(),
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: stokController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Stok Awal',
                    border: OutlineInputBorder(),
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
                onPressed: () {
                  // Add product logic here - will be implemented later
                  Navigator.pop(context);
                  Get.snackbar(
                    'Info',
                    'Fitur tambah produk akan segera tersedia',
                  );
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

  // Helper method to safely parse dynamic values to int
  int _parseToInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  // Helper method to get product name with fallbacks
  String _getNamaProduct(Map<String, dynamic> item) {
    return item['nama'] ??
        item['name'] ??
        item['product_name'] ??
        item['roti_nama'] ??
        'Nama tidak tersedia';
  }

  // Helper method to get price display
  String _getHargaDisplay(Map<String, dynamic> item, int harga) {
    if (harga > 0) {
      return 'Rp ${controller.formatCurrency(harga)}';
    }

    // Try alternative price fields
    final altHarga = item['price'] ?? item['harga_jual'] ?? item['cost'];
    if (altHarga != null) {
      final parsedPrice = _parseToInt(altHarga);
      if (parsedPrice > 0) {
        return 'Rp ${controller.formatCurrency(parsedPrice)}';
      }
    }

    return 'Harga: -';
  }
}
