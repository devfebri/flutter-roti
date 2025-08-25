import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/rotipo_controller.dart';

class MultipleProductPoForm extends StatefulWidget {
  final Map<String, dynamic>? roti;
  final bool isEdit;
  final Map<String, dynamic>? poGroup;

  const MultipleProductPoForm({
    super.key,
    this.roti,
    this.isEdit = false,
    this.poGroup,
  });

  @override
  State<MultipleProductPoForm> createState() => _MultipleProductPoFormState();
}

class _MultipleProductPoFormState extends State<MultipleProductPoForm> {
  final controller = Get.find<RotipoController>();
  final formKey = GlobalKey<FormState>();
  final deskripsiController = TextEditingController();
  final tanggalPoController = TextEditingController();
  final searchController = TextEditingController();

  final filteredProducts = <Map<String, dynamic>>[].obs;
  final productQuantities = <int, int>{}.obs;

  @override
  void initState() {
    super.initState();

    // Initialize form data
    if (widget.isEdit && widget.poGroup != null) {
      // Edit mode - populate with existing data
      deskripsiController.text = widget.poGroup!['deskripsi'] ?? '';
      tanggalPoController.text = widget.poGroup!['tanggal_order'] ?? '';
    } else if (widget.roti != null) {
      // Legacy single roti edit
      deskripsiController.text = widget.roti!['deskripsi'] ?? '';
      tanggalPoController.text = widget.roti!['tanggal_order'] ?? '';
    } else {
      // New PO mode
      tanggalPoController.text = DateFormat(
        'yyyy-MM-dd',
      ).format(DateTime.now());
    }

    // Initialize filtered products
    ever(controller.rotiRawList, (List<dynamic> products) {
      filteredProducts.value = products.cast<Map<String, dynamic>>();
    });

    // Set initial filtered products
    filteredProducts.value =
        controller.rotiRawList.cast<Map<String, dynamic>>();
  }

  @override
  void dispose() {
    deskripsiController.dispose();
    tanggalPoController.dispose();
    searchController.dispose();
    super.dispose();
  }

  void _filterProducts(String query) {
    if (query.isEmpty) {
      filteredProducts.value =
          controller.rotiRawList.cast<Map<String, dynamic>>();
    } else {
      filteredProducts.value =
          controller.rotiRawList
              .cast<Map<String, dynamic>>()
              .where(
                (product) => product['tampil']
                    .toString()
                    .toLowerCase()
                    .contains(query.toLowerCase()),
              )
              .toList();
    }
  }

  void _showQuantityDialog(Map<String, dynamic> product) {
    final quantityController = TextEditingController(
      text: productQuantities[product['id']]?.toString() ?? '1',
    );

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Jumlah untuk ${product['tampil']}'),
            content: TextFormField(
              controller: quantityController,
              decoration: const InputDecoration(
                labelText: 'Jumlah',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.numbers),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) {
                if (value == null || value.isEmpty) return 'Jumlah harus diisi';
                final qty = int.tryParse(value);
                if (qty == null || qty <= 0) return 'Jumlah harus lebih dari 0';
                return null;
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  final qty = int.tryParse(quantityController.text);
                  if (qty != null && qty > 0) {
                    setState(() {
                      productQuantities[product['id']] = qty;
                    });
                    controller.addProductToSelection(product, qty);
                    Navigator.pop(context);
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

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.roti == null ? 'Tambah Purchase Order' : 'Edit Purchase Order',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Auto-generated Kode PO Display
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    border: Border.all(color: Colors.green.shade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.qr_code, color: Colors.green.shade700),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kode PO (Auto-Generated)',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Obx(
                              () => Text(
                                controller.nextKodePo.value.isNotEmpty
                                    ? controller.nextKodePo.value
                                    : 'Loading...',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: controller.fetchNextKodePo,
                        icon: Icon(Icons.refresh, color: Colors.green.shade700),
                        tooltip: 'Refresh Kode PO',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Multiple Product Selection
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(8),
                            topRight: Radius.circular(8),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.bakery_dining,
                              color: Colors.brown,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Pilih Produk Roti (Multiple Selection)',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            Obx(
                              () => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${controller.selectedProducts.length} produk',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Search field
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: TextFormField(
                          controller: searchController,
                          decoration: InputDecoration(
                            hintText: 'Cari produk roti...',
                            prefixIcon: const Icon(Icons.search),
                            border: const OutlineInputBorder(),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            suffixIcon:
                                searchController.text.isNotEmpty
                                    ? IconButton(
                                      onPressed: () {
                                        searchController.clear();
                                        _filterProducts('');
                                      },
                                      icon: const Icon(Icons.clear),
                                    )
                                    : null,
                          ),
                          onChanged: _filterProducts,
                        ),
                      ),

                      // Selected products list
                      Obx(
                        () =>
                            controller.selectedProducts.isNotEmpty
                                ? Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.green.shade200,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Text(
                                            'Produk Terpilih:',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const Spacer(),
                                          TextButton(
                                            onPressed:
                                                controller
                                                    .clearSelectedProducts,
                                            child: const Text(
                                              'Hapus Semua',
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      ...controller.selectedProducts.map((
                                        item,
                                      ) {
                                        final product =
                                            item['product']
                                                as Map<String, dynamic>;
                                        final quantity =
                                            item['quantity'] as int;
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 2,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '${product['tampil']} x $quantity',
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                              IconButton(
                                                onPressed:
                                                    () => controller
                                                        .removeProductFromSelection(
                                                          product['id'],
                                                        ),
                                                icon: const Icon(
                                                  Icons.remove_circle,
                                                  color: Colors.red,
                                                  size: 18,
                                                ),
                                                constraints:
                                                    const BoxConstraints(),
                                                padding: EdgeInsets.zero,
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                      const Divider(),
                                      Text(
                                        'Total Items: ${controller.getTotalItems()}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                                : const SizedBox.shrink(),
                      ),

                      // Product list
                      Container(
                        height: 200,
                        margin: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Obx(() {
                          if (filteredProducts.isEmpty) {
                            return const Center(
                              child: Text(
                                'Tidak ada produk ditemukan',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            );
                          }

                          return ListView.builder(
                            itemCount: filteredProducts.length,
                            itemBuilder: (context, index) {
                              final product = filteredProducts[index];
                              final isSelected = controller.selectedProducts
                                  .any(
                                    (p) => p['product']['id'] == product['id'],
                                  );

                              return ListTile(
                                title: Text(product['tampil'] ?? ''),
                                trailing:
                                    isSelected
                                        ? const Icon(
                                          Icons.check_circle,
                                          color: Colors.green,
                                        )
                                        : const Icon(
                                          Icons.add_circle_outline,
                                          color: Colors.grey,
                                        ),
                                selected: isSelected,
                                selectedTileColor: Colors.green.withOpacity(
                                  0.1,
                                ),
                                onTap: () => _showQuantityDialog(product),
                              );
                            },
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Tanggal PO
                TextFormField(
                  controller: tanggalPoController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal PO',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate:
                          DateTime.tryParse(tanggalPoController.text) ??
                          DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      tanggalPoController.text = DateFormat(
                        'yyyy-MM-dd',
                      ).format(picked);
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Tanggal PO harus diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Deskripsi
                TextFormField(
                  controller: deskripsiController,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.note_alt),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Deskripsi harus diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Frontliner selection removed
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            controller.clearSelectedProducts();
            Navigator.pop(context);
          },
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (formKey.currentState!.validate()) {
              // Validate that at least one product is selected
              if (controller.selectedProducts.isEmpty) {
                Get.snackbar(
                  'Error',
                  'Pilih minimal satu produk roti',
                  backgroundColor: Colors.red.shade100,
                );
                return;
              }

              final data = <String, dynamic>{
                'deskripsi': deskripsiController.text.trim(),
                'tanggal_order': tanggalPoController.text.trim(),
              };

              // Frontliner_id removed

              try {
                if (widget.isEdit && widget.poGroup != null) {
                  // Edit mode - update existing PO
                  await controller.updateRotiPo(
                    widget.poGroup!['id']?.toString() ?? '',
                    data,
                  );

                  Get.snackbar(
                    'Sukses',
                    'PO berhasil diupdate',
                    backgroundColor: Colors.green,
                    colorText: Colors.white,
                  );
                } else if (widget.roti == null) {
                  // New PO mode
                  await controller.addRotiPo(data);
                  Get.snackbar(
                    'Sukses',
                    'PO berhasil ditambahkan',
                    backgroundColor: Colors.green,
                    colorText: Colors.white,
                  );
                } else {
                  // Legacy single product edit
                  Get.snackbar(
                    'Info',
                    'Edit single product belum tersedia',
                    backgroundColor: Colors.orange.shade100,
                  );
                  return;
                }

                Navigator.pop(context);
              } catch (e) {
                Get.snackbar(
                  'Error',
                  'Gagal menyimpan: $e',
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          child: Text(
            widget.isEdit
                ? 'Update'
                : (widget.roti == null ? 'Order' : 'Update'),
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}
