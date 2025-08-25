import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sp_util/sp_util.dart';

import '../../../data/transaksi_provider.dart';

class TransaksiController extends GetxController {
  final TransaksiProvider transaksiProvider = TransaksiProvider();
  // Observable variables
  var transaksiList = <dynamic>[].obs;
  var isLoading = false.obs;
  var name = ''.obs;
  var role = ''.obs;
  var availableProducts = <dynamic>[].obs;
  var selectedProducts = <Map<String, dynamic>>[].obs;

  // Observable for search functionality
  var searchQuery = ''.obs;
  var filteredProducts = <dynamic>[].obs;

  // Form controllers
  final formKey = GlobalKey<FormState>();
  final searchController = TextEditingController();
  final kodeTransaksiController = TextEditingController();
  final namaCustomerController = TextEditingController();
  final namaBarangController = TextEditingController();
  final hargaController = TextEditingController();
  final jumlahController = TextEditingController();
  final totalHargaController = TextEditingController();
  final metodePembayaranController = TextEditingController();
  final statusController = TextEditingController();
  final tanggalController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    // Load user data
    name.value = SpUtil.getString('name') ?? '';
    role.value = SpUtil.getString('role') ?? '';
    print('TransaksiController initialized');
    print('Name: ${name.value}');
    print('Role: ${role.value}');

    // Initialize date
    tanggalController.text = _formatDate(DateTime.now());

    // Load initial data
    getTransaksiList();
    loadAvailableProducts();
  }

  // Helper function to safely parse stock value as int
  int parseStok(dynamic stok) {
    if (stok == null) return 0;
    if (stok is int) return stok;
    if (stok is String) return int.tryParse(stok) ?? 0;
    return 0;
  }

  // Helper function to safely parse price value as int
  int parsePrice(dynamic price) {
    if (price == null) return 0;
    if (price is int) return price;
    if (price is double) return price.toInt();
    if (price is String) return int.tryParse(price) ?? 0;
    return 0;
  }

  // Helper function to safely parse ID value as int (nullable)
  int? parseId(dynamic id) {
    if (id == null) return null;
    if (id is int) return id;
    if (id is String) return int.tryParse(id);
    return null;
  }

  // Get stock indicator color
  Color getStokColor(int stok) {
    if (stok == 0) return Colors.red;
    if (stok <= 10) return Colors.orange;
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

  // Format date
  String formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  // Format date helper
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    kodeTransaksiController.dispose();
    namaCustomerController.dispose();
    namaBarangController.dispose();
    hargaController.dispose();
    jumlahController.dispose();
    totalHargaController.dispose();
    metodePembayaranController.dispose();
    statusController.dispose();
    tanggalController.dispose();
    searchController.dispose();
    super.onClose();
  }

  Future<void> getTransaksiList() async {
    try {
      isLoading.value = true;
      final result = await transaksiProvider.getTransaksiList();

      // Filter transaksi hanya untuk hari ini (local date, ignore time)
      final today = DateTime.now();
      final filteredResult =
          result.where((transaksi) {
            if (transaksi['created_at'] == null) return false;
            try {
              final createdAt =
                  DateTime.parse(transaksi['created_at'].toString()).toLocal();
              return createdAt.year == today.year &&
                  createdAt.month == today.month &&
                  createdAt.day == today.day;
            } catch (e) {
              print('Error parsing date: ${transaksi['created_at']} - $e');
              return false;
            }
          }).toList();

      transaksiList.value = filteredResult;
      print(
        'TransaksiList loaded: ${transaksiList.length} items for today (${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')})',
      );
    } catch (e) {
      print('Error loading transaksi: $e');
      Get.snackbar('Error', 'Gagal memuat data transaksi');
    } finally {
      isLoading.value = false;
    }
  }

  // Load available products for transaction
  Future<void> loadAvailableProducts() async {
    try {
      isLoading.value = true;
      final result = await transaksiProvider.getProdukTransaksi();
      availableProducts.value = result;
      filteredProducts.value = result; // Initialize filtered products
      print('Products loaded: ${availableProducts.length} items');
      // Debug: Print first product data structure
      if (result.isNotEmpty) {
        print('First product data: ${result.first}');
      }
    } catch (e) {
      print('Error loading products: $e');
      Get.snackbar('Error', 'Gagal memuat data produk');
      // Fallback to empty list
      availableProducts.value = [];
      filteredProducts.value = [];
    } finally {
      isLoading.value = false;
    }
  }

  // Load next kode transaksi
  Future<void> loadNextKodeTransaksi() async {
    try {
      final kodeTransaksi = await transaksiProvider.getNextKodeTransaksi();
      kodeTransaksiController.text = kodeTransaksi;
      print('Next kode transaksi loaded: $kodeTransaksi');
    } catch (e) {
      print('Error loading next kode transaksi: $e');
      kodeTransaksiController.text = 'AUTO-GENERATED';
    }
  }

  // Filter products based on search query
  void filterProducts(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      filteredProducts.value = availableProducts;
    } else {
      filteredProducts.value =
          availableProducts.where((product) {
            final namaRoti = product['nama']?.toString().toLowerCase() ?? '';
            final rasaRoti =
                product['rasa_roti']?.toString().toLowerCase() ?? '';
            final searchLower = query.toLowerCase();
            return namaRoti.contains(searchLower) ||
                rasaRoti.contains(searchLower);
          }).toList();
    }
  }

  // Add product to selection for multiple products
  void addProductToSelection(Map<String, dynamic> product, int quantity) {
    final existingIndex = selectedProducts.indexWhere(
      (p) => p['stok_history_id'] == product['stok_history_id'],
    );

    if (existingIndex >= 0) {
      // Update existing product quantity
      selectedProducts[existingIndex]['jumlah'] = quantity;
      if (quantity <= 0) {
        selectedProducts.removeAt(existingIndex);
      }
    } else if (quantity > 0) {
      // Add new product
      selectedProducts.add({
        'roti_id': product['id'],
        'stok_history_id': product['stok_history_id'],
        'nama_roti': product['nama'],
        'rasa_roti': product['rasa_roti'],
        'harga_satuan': parsePrice(product['harga']),
        'jumlah': quantity,
        'stok_tersedia': parseStok(product['stok']),
      });
    }
    calculateTotal();
  }

  // Remove product from selection
  void removeProductFromSelection(int stokHistoryId) {
    selectedProducts.removeWhere((p) => p['stok_history_id'] == stokHistoryId);
    calculateTotal();
  }

  // Clear all selected products
  void clearSelectedProducts() {
    selectedProducts.clear();
    calculateTotal();
  }

  // Get selected product quantity
  int getSelectedQuantity(int stokHistoryId) {
    final product = selectedProducts.firstWhereOrNull(
      (p) => p['stok_history_id'] == stokHistoryId,
    );
    return product?['jumlah'] ?? 0;
  }

  // Calculate total when products change
  void calculateTotal() {
    double total = 0;
    for (final product in selectedProducts) {
      final harga = product['harga_satuan'] ?? 0;
      final jumlah = product['jumlah'] ?? 0;
      total += harga * jumlah;
    }
    totalHargaController.text = total.toInt().toString();
  }

  // Validate stock for all selected products
  bool validateAllStock() {
    for (final product in selectedProducts) {
      final jumlahBeli = product['jumlah'] ?? 0;
      final stokTersedia = product['stok_tersedia'] ?? 0;

      if (stokTersedia < jumlahBeli) {
        Get.snackbar(
          'Stok Tidak Cukup',
          'Produk ${product['nama_roti']}: Stok tersedia ${stokTersedia}, diminta ${jumlahBeli}',
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
          duration: const Duration(seconds: 3),
        );
        return false;
      }
    }
    return true;
  }

  Future<void> addTransaksi() async {
    // Validate customer name
    if (namaCustomerController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Nama customer harus diisi',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
      return;
    }

    // Validate selected products
    if (selectedProducts.isEmpty) {
      Get.snackbar(
        'Error',
        'Pilih minimal satu produk',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
      return;
    }

    if (!validateAllStock()) {
      return;
    }

    try {
      isLoading.value = true;

      final data = {
        'user_id': SpUtil.getInt('id')?.toString() ?? '0',
        'nama_customer': namaCustomerController.text.trim(),
        'metode_pembayaran':
            metodePembayaranController.text.isNotEmpty
                ? metodePembayaranController.text
                : 'Cash',
        'tanggal_transaksi': tanggalController.text,
        'products':
            selectedProducts
                .map(
                  (product) => {
                    'stok_history_id': product['stok_history_id'],
                    'jumlah': product['jumlah'],
                    'harga_satuan': product['harga_satuan'],
                  },
                )
                .toList(),
      };

      print('=== DEBUGGING MULTIPLE PRODUCTS DATA ===');
      print('Data being sent to API: $data');

      final success = await transaksiProvider.addTransaksi(data);

      if (success) {
        // Refresh product list to get updated stock
        await loadAvailableProducts();

        Get.snackbar(
          'Sukses',
          'Transaksi berhasil ditambahkan',
          backgroundColor: Colors.green[100],
          colorText: Colors.green[800],
        );
        clearForm();
        Get.back();
        await getTransaksiList();
      } else {
        Get.snackbar(
          'Error',
          'Gagal menambahkan transaksi',
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
        );
      }
    } catch (e) {
      print('Error adding transaksi: $e');
      Get.snackbar(
        'Error',
        'Terjadi kesalahan saat menambahkan transaksi',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteTransaksi(int id) async {
    try {
      isLoading.value = true;
      final success = await transaksiProvider.deleteTransaksi(id);
      if (success) {
        // Refresh product list to get updated stock after deletion
        await loadAvailableProducts();

        Get.snackbar(
          'Sukses',
          'Transaksi berhasil dihapus dan stok dikembalikan',
          backgroundColor: Colors.green[100],
          colorText: Colors.green[800],
        );
        await getTransaksiList();
      } else {
        Get.snackbar(
          'Error',
          'Gagal menghapus transaksi',
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
        );
      }
    } catch (e) {
      print('Error deleting transaksi: $e');
      Get.snackbar(
        'Error',
        'Terjadi kesalahan: $e',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Clear form and reset values
  void clearForm() {
    kodeTransaksiController.clear();
    namaCustomerController.clear();
    namaBarangController.clear();
    hargaController.clear();
    jumlahController.clear();
    totalHargaController.clear();
    metodePembayaranController.clear();
    statusController.clear();
    searchController.clear();
    searchQuery.value = '';
    filteredProducts.value = availableProducts;
    clearSelectedProducts();
    tanggalController.text = _formatDate(DateTime.now());
    // Load next kode transaksi when clearing form
    loadNextKodeTransaksi();
  }

  void showAddTransaksiForm(BuildContext context) {
    // Load kode transaksi saat form dibuka
    loadNextKodeTransaksi();

    showDialog(
      context: context,
      builder: (context) => buildAddTransaksiDialog(),
    );
  }

  Widget buildAddTransaksiDialog() {
    return AlertDialog(
      title: const Text('Tambah Transaksi Penjualan'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Kode Transaksi field (read-only)
                TextFormField(
                  controller: kodeTransaksiController,
                  decoration: const InputDecoration(
                    labelText: 'Kode Transaksi',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.receipt_long),
                    hintText: 'Auto-generated',
                  ),
                  readOnly: true,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 16),

                // Customer name field
                TextFormField(
                  controller: namaCustomerController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Customer',
                    border: OutlineInputBorder(),
                    hintText: 'Masukkan nama customer',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama customer harus diisi';
                    }
                    if (value.trim().length < 2) {
                      return 'Nama customer minimal 2 karakter';
                    }
                    return null;
                  },
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                ),
                const SizedBox(height: 16),

                // Product selection with search functionality
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'Pilih Produk',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      // Search field
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TextField(
                          controller: searchController,
                          decoration: InputDecoration(
                            hintText: 'Cari produk roti...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon:
                                searchController.text.isNotEmpty
                                    ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        searchController.clear();
                                        filterProducts('');
                                      },
                                    )
                                    : null,
                            border: const OutlineInputBorder(),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          onChanged: filterProducts,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 120,
                        child: Obx(
                          () =>
                              filteredProducts.isEmpty
                                  ? const Center(
                                    child: Text(
                                      'Tidak ada produk yang ditemukan',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  )
                                  : ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    itemCount: filteredProducts.length,
                                    itemBuilder: (context, index) {
                                      final product = filteredProducts[index];
                                      final stokHistoryId =
                                          parseId(product['stok_history_id']) ??
                                          0;
                                      final selectedQty = getSelectedQuantity(
                                        stokHistoryId,
                                      );
                                      final isSelected = selectedQty > 0;

                                      return Container(
                                        width: 140,
                                        margin: const EdgeInsets.only(
                                          right: 8,
                                          bottom: 12,
                                        ),
                                        child: Card(
                                          elevation: isSelected ? 4 : 1,
                                          color:
                                              isSelected
                                                  ? Colors.blue[50]
                                                  : null,
                                          child: InkWell(
                                            onTap:
                                                () => _showQuantityDialog(
                                                  product,
                                                ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Icon(
                                                        Icons.bakery_dining,
                                                        size: 16,
                                                        color:
                                                            isSelected
                                                                ? Colors.blue
                                                                : Colors.grey,
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Expanded(
                                                        child: Text(
                                                          product['nama']
                                                                  ?.toString() ??
                                                              'Nama tidak tersedia',
                                                          style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 12,
                                                            color:
                                                                isSelected
                                                                    ? Colors
                                                                        .blue
                                                                    : null,
                                                          ),
                                                          maxLines: 1,
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    'Rp ${formatCurrency(parsePrice(product['harga']))}',
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  if (isSelected)
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 6,
                                                            vertical: 2,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.blue,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        'Qty: $selectedQty',
                                                        style: const TextStyle(
                                                          fontSize: 9,
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 6,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: getStokColor(
                                                        parseStok(
                                                          product['stok'],
                                                        ),
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      'Stok: ${parseStok(product['stok'])}',
                                                      style: const TextStyle(
                                                        fontSize: 9,
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Selected products list
                Obx(
                  () =>
                      selectedProducts.isNotEmpty
                          ? Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.green[300]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Text(
                                    'Produk Dipilih',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: selectedProducts.length,
                                  itemBuilder: (context, index) {
                                    final product = selectedProducts[index];
                                    return ListTile(
                                      dense: true,
                                      leading: const Icon(
                                        Icons.bakery_dining,
                                        size: 20,
                                      ),
                                      title: Text(
                                        product['nama_roti'] ?? '',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      subtitle: Text(
                                        'Rp ${formatCurrency(product['harga_satuan'])} x ${product['jumlah']}',
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Rp ${formatCurrency(product['harga_satuan'] * product['jumlah'])}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.remove_circle,
                                              color: Colors.red,
                                            ),
                                            iconSize: 20,
                                            onPressed:
                                                () => removeProductFromSelection(
                                                  product['stok_history_id'],
                                                ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          )
                          : const SizedBox(),
                ),
                const SizedBox(height: 16),

                // Total field (read-only)
                TextFormField(
                  controller: totalHargaController,
                  decoration: const InputDecoration(
                    labelText: 'Total Harga',
                    border: OutlineInputBorder(),
                    prefixText: 'Rp ',
                  ),
                  readOnly: true,
                ),
                const SizedBox(height: 16),

                // Payment method field
                TextFormField(
                  controller: metodePembayaranController,
                  decoration: const InputDecoration(
                    labelText: 'Metode Pembayaran',
                    border: OutlineInputBorder(),
                    hintText: 'Cash',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            clearForm();
            Get.back();
          },
          child: const Text('Batal'),
        ),
        Obx(
          () => ElevatedButton(
            onPressed: isLoading.value ? null : addTransaksi,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child:
                isLoading.value
                    ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                    : const Text(
                      'Simpan',
                      style: TextStyle(color: Colors.white),
                    ),
          ),
        ),
      ],
    );
  }

  // Show quantity dialog for product selection
  void _showQuantityDialog(Map<String, dynamic> product) {
    final stokHistoryId = parseId(product['stok_history_id']) ?? 0;
    final currentQty = getSelectedQuantity(stokHistoryId);
    final maxStok = parseStok(product['stok']);
    final qtyController = TextEditingController(text: currentQty.toString());

    Get.dialog(
      AlertDialog(
        title: Text('Pilih Jumlah'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              product['nama']?.toString() ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('Stok tersedia: $maxStok'),
            const SizedBox(height: 16),
            TextFormField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Jumlah',
                border: const OutlineInputBorder(),
                suffixText: 'Max: $maxStok',
              ),
              validator: (value) {
                final qty = int.tryParse(value ?? '') ?? 0;
                if (qty < 0) return 'Jumlah tidak boleh negatif';
                if (qty > maxStok) return 'Melebihi stok tersedia';
                return null;
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final qty = int.tryParse(qtyController.text) ?? 0;
              if (qty >= 0 && qty <= maxStok) {
                addProductToSelection(product, qty);
                Get.back();
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Build transaction card with multiple products
  Widget buildTransaksiCard(Map<String, dynamic> transaksi, int index) {
    // Parse values safely
    final namaCustomer = transaksi['nama_customer']?.toString() ?? '';
    final totalHarga = parsePrice(transaksi['total_harga']);
    final metodePembayaran =
        transaksi['metode_pembayaran']?.toString() ?? 'Cash';
    final tanggal = transaksi['created_at']?.toString() ?? '';
    final transaksiRoti = transaksi['transaksi_roti'] as List<dynamic>? ?? [];
    print("total ${transaksi['total_harga']}");
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      elevation: 2,
      child: ExpansionTile(
        title: Text(
          namaCustomer.isNotEmpty ? namaCustomer : 'Customer #${index + 1}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shopping_cart, size: 16, color: Colors.brown[600]),
                const SizedBox(width: 4),
                Text(
                  '${transaksiRoti.length} item${transaksiRoti.length > 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'Total: Rp ${formatCurrency(totalHarga)}',
              style: TextStyle(
                color: Colors.green[700],
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                metodePembayaran,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.green[800],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
              onPressed: () => _showDeleteConfirmation(transaksi),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Nama Customer', namaCustomer),
                const SizedBox(height: 8),
                const Text(
                  'Detail Produk:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                ...transaksiRoti.map<Widget>((item) {
                  // print("item h satuan : ${item['harga_satuan']}");
                  final namaRoti =
                      item['roti']?['nama_roti']?.toString() ??
                      'Produk tidak tersedia';
                  final jumlah =
                      int.tryParse(item['jumlah']?.toString() ?? '0') ?? 0;
                  final hargaSatuan = parsePrice(item['harga_satuan']);
                  // print("Harga satuan : $hargaSatuan");
                  final subtotal = hargaSatuan * jumlah;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.bakery_dining,
                              size: 16,
                              color: Colors.brown[600],
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                namaRoti,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Qty: $jumlah pcs'),
                            Text('@ Rp ${formatCurrency(hargaSatuan)}'),
                            Text(
                              'Rp ${formatCurrency(subtotal)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
                const SizedBox(height: 8),
                const Divider(),
                _buildDetailRow(
                  'Total Harga',
                  'Rp ${formatCurrency(totalHarga)}',
                  isTotal: true,
                ),
                _buildDetailRow('Metode Pembayaran', metodePembayaran),
                _buildDetailRow('Tanggal', formatDate(tanggal)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Build detail row for transaction details
  Widget _buildDetailRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal ? Colors.green[700] : null,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.green[700] : null,
            ),
          ),
        ],
      ),
    );
  }

  // Show delete confirmation dialog
  void _showDeleteConfirmation(Map<String, dynamic> transaksi) {
    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Apakah Anda yakin ingin menghapus transaksi ini?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              deleteTransaksi(transaksi['id']);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
