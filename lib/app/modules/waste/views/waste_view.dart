import 'package:app_putri/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sp_util/sp_util.dart';
import 'package:flutter/services.dart';
import '../controllers/waste_controller.dart';

class WasteView extends GetView<WasteController> {
  const WasteView({super.key});

  @override
  Widget build(BuildContext context) {
    final role = SpUtil.getString('role');
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.offAllNamed(Routes.DASHBOARD),
          tooltip: 'Kembali',
        ),
        title: const Text('Manajemen Waste'),
        centerTitle: true,
        backgroundColor: Colors.green,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Color(0xFFFFFFFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.wasteList.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada data waste',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tambahkan waste untuk sisa stok yang tidak terjual',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.wasteList.length,
            itemBuilder: (context, index) {
              final waste = controller.wasteList[index];
              final namaRoti = waste['nama_roti'] ?? '-';
              final rasaRoti = waste['rasa_roti'] ?? '-';
              final tanggalStok = waste['tanggal'] ?? '-';
              final tanggalExpired = waste['tanggal_expired'] ?? '-';

              return Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                margin: const EdgeInsets.only(bottom: 20),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '$namaRoti - $rasaRoti',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.person,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Oleh: ${waste['name'] ?? '-'}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.note,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    waste['keterangan'] ??
                                        'Tidak ada keterangan',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                Chip(
                                  label: Text(
                                    'Stok Awal: ${waste['stok_awal'] ?? '-'}',
                                  ),
                                  backgroundColor: Colors.blue[50],
                                  labelStyle: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Chip(
                                  label: Text('Sisa: ${waste['stok'] ?? '-'}'),
                                  backgroundColor: Colors.orange[50],
                                  labelStyle: const TextStyle(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    'Waste: ${waste['jumlah_waste'] ?? '-'}',
                                  ),
                                  backgroundColor: Colors.red[50],
                                  labelStyle: const TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Chip(
                                  label: Text('Tgl Stok: $tanggalStok'),
                                  backgroundColor: Colors.purple[50],
                                  labelStyle: const TextStyle(
                                    color: Colors.purple,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Chip(
                                  label: Text('Expired: $tanggalExpired'),
                                  backgroundColor: Colors.grey[200],
                                  labelStyle: const TextStyle(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (role == 'admin' || role == 'kepalatokokios')
                        Column(
                          children: [
                            // CircleAvatar(
                            //   backgroundColor: Colors.blue[50],
                            //   child: IconButton(
                            //     icon: const Icon(
                            //       Icons.edit,
                            //       color: Colors.blue,
                            //       size: 20,
                            //     ),
                            //     onPressed: () {
                            //       _showWasteForm(context, waste: waste);
                            //     },
                            //     tooltip: 'Edit',
                            //   ),
                            // ),
                            // const SizedBox(height: 8),
                            // CircleAvatar(
                            //   backgroundColor: Colors.red[50],
                            //   child: IconButton(
                            //     icon: const Icon(
                            //       Icons.delete,
                            //       color: Colors.red,
                            //       size: 20,
                            //     ),
                            //     onPressed: () async {
                            //       final confirm = await showDialog<bool>(
                            //         context: context,
                            //         builder:
                            //             (context) => AlertDialog(
                            //               title: const Text('Konfirmasi Hapus'),
                            //               content: const Text(
                            //                 'Yakin ingin menghapus data ini?',
                            //               ),
                            //               actions: [
                            //                 TextButton(
                            //                   onPressed:
                            //                       () => Navigator.of(
                            //                         context,
                            //                       ).pop(false),
                            //                   child: const Text('Batal'),
                            //                 ),
                            //                 TextButton(
                            //                   onPressed:
                            //                       () => Navigator.of(
                            //                         context,
                            //                       ).pop(true),
                            //                   child: const Text('Hapus'),
                            //                 ),
                            //               ],
                            //             ),
                            //       );
                            //       if (confirm == true) {
                            //         final id = int.tryParse(
                            //           waste['id'].toString(),
                            //         );
                            //         if (id != null) {
                            //           await controller.deleteWaste(id);
                            //         } else {
                            //           Get.snackbar(
                            //             'Error',
                            //             'ID PO tidak valid',
                            //           );
                            //         }
                            //       }
                            //     },
                            //     tooltip: 'Hapus',
                            //   ),
                            // ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showWasteForm(context),
        backgroundColor: Colors.green,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Tambah Waste',
          style: TextStyle(color: Colors.white),
        ),
        elevation: 4,
      ),
    );
  }

  void _showWasteForm(BuildContext context, {Map<String, dynamic>? waste}) {
    final keteranganController = TextEditingController(
      text: waste?['keterangan'] ?? '',
    );
    final formKey = GlobalKey<FormState>();

    // Clear selection for new waste
    if (waste == null) {
      controller.clearSelection();
      controller.fetchNextKodeWaste(); // Refresh kode waste for new entry
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder:
              (context, setState) => Dialog(
                insetPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.9,
                    minWidth: 300,
                  ),
                  child: SingleChildScrollView(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header with close button
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  waste == null ? 'Tambah Waste' : 'Edit Waste',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.grey,
                                  ),
                                  onPressed: () => Navigator.of(context).pop(),
                                  tooltip: 'Tutup',
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Kode Waste field - auto-generated for new waste
                            if (waste == null) ...[
                              Obx(
                                () => Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.green[50],
                                    border: Border.all(
                                      color: Colors.green[200]!,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.auto_fix_high,
                                        color: Colors.green[700],
                                        size: 20,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Kode Waste (Auto-Generated)',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.grey,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              controller
                                                      .nextKodeWaste
                                                      .value
                                                      .isEmpty
                                                  ? 'Memuat kode waste...'
                                                  : controller
                                                      .nextKodeWaste
                                                      .value,
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green[700],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.refresh,
                                          color: Colors.green[700],
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          controller.fetchNextKodeWaste();
                                        },
                                        tooltip: 'Refresh kode',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ] else ...[
                              // For editing existing waste, show the current code
                              TextFormField(
                                initialValue:
                                    waste['kode_waste']?.toString() ?? '',
                                decoration: InputDecoration(
                                  labelText: 'Kode Waste',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  prefixIcon: const Icon(Icons.qr_code),
                                  enabled:
                                      false, // Read-only for existing waste
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),

                            // Product selection section - redesigned like PO
                            if (waste == null) ...[
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.green[50],
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(12),
                                          topRight: Radius.circular(12),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.inventory_2,
                                            color: Colors.green[700],
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          const Text(
                                            'Pilih Stok untuk Waste',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        children: [
                                          // Available stock list
                                          Obx(() {
                                            final list =
                                                controller.availableStokList;
                                            if (list.isEmpty) {
                                              return Container(
                                                padding: const EdgeInsets.all(
                                                  16,
                                                ),
                                                child: const Text(
                                                  'Tidak ada stok tersedia untuk di-waste',
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                              );
                                            }
                                            return Column(
                                              children: [
                                                // Header for available stock
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 8,
                                                      ),
                                                  child: const Text(
                                                    'Stok Tersedia:',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                                // Available stock cards
                                                ...list.map((stok) {
                                                  final isSelected = controller
                                                      .selectedProducts
                                                      .any(
                                                        (product) =>
                                                            product['stok_history_id'] ==
                                                            stok['id'],
                                                      );

                                                  return Card(
                                                    elevation: 2,
                                                    margin:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 4,
                                                        ),
                                                    child: ListTile(
                                                      dense: true,
                                                      leading: CircleAvatar(
                                                        backgroundColor:
                                                            isSelected
                                                                ? Colors
                                                                    .green[100]
                                                                : Colors
                                                                    .grey[200],
                                                        child: Icon(
                                                          isSelected
                                                              ? Icons
                                                                  .check_circle
                                                              : Icons
                                                                  .add_circle_outline,
                                                          color:
                                                              isSelected
                                                                  ? Colors.green
                                                                  : Colors.grey,
                                                          size: 20,
                                                        ),
                                                      ),
                                                      title: Text(
                                                        '${stok['nama_roti']} - ${stok['rasa_roti']}',
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                      subtitle: Text(
                                                        'Sisa: ${stok['stok']} pcs | ${stok['tanggal']}',
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      trailing:
                                                          isSelected
                                                              ? IconButton(
                                                                icon: const Icon(
                                                                  Icons
                                                                      .remove_circle,
                                                                  color:
                                                                      Colors
                                                                          .red,
                                                                ),
                                                                onPressed: () {
                                                                  controller
                                                                      .removeProductFromSelection(
                                                                        stok['id'],
                                                                      );
                                                                  setState(
                                                                    () {},
                                                                  );
                                                                },
                                                              )
                                                              : IconButton(
                                                                icon: const Icon(
                                                                  Icons
                                                                      .add_circle,
                                                                  color:
                                                                      Colors
                                                                          .green,
                                                                ),
                                                                onPressed: () {
                                                                  _showQuantityDialog(
                                                                    context,
                                                                    stok,
                                                                    setState,
                                                                  );
                                                                },
                                                              ),
                                                    ),
                                                  );
                                                }).toList(),
                                              ],
                                            );
                                          }),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Selected products section
                              Obx(() {
                                if (controller.selectedProducts.isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                return Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.orange[300]!,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.orange[50],
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(12),
                                            topRight: Radius.circular(12),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.delete_outline,
                                              color: Colors.orange[700],
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'Stok Dipilih untuk Waste (${controller.selectedProducts.length})',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          children:
                                              controller.selectedProducts
                                                  .map(
                                                    (product) => Card(
                                                      elevation: 2,
                                                      margin:
                                                          const EdgeInsets.symmetric(
                                                            vertical: 4,
                                                          ),
                                                      child: ListTile(
                                                        dense: true,
                                                        leading: CircleAvatar(
                                                          backgroundColor:
                                                              Colors.red[100],
                                                          child: const Icon(
                                                            Icons
                                                                .delete_outline,
                                                            color: Colors.red,
                                                            size: 16,
                                                          ),
                                                        ),
                                                        title: Text(
                                                          '${product['nama_roti']} - ${product['rasa_roti']}',
                                                          style:
                                                              const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 13,
                                                              ),
                                                        ),
                                                        subtitle: Text(
                                                          'Waste: ${product['jumlah_waste']} dari ${product['stok_tersedia']} pcs',
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 12,
                                                              ),
                                                        ),
                                                        trailing: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            IconButton(
                                                              icon: const Icon(
                                                                Icons.edit,
                                                                size: 16,
                                                              ),
                                                              onPressed: () {
                                                                _showEditQuantityDialog(
                                                                  context,
                                                                  product,
                                                                  setState,
                                                                );
                                                              },
                                                            ),
                                                            IconButton(
                                                              icon: const Icon(
                                                                Icons
                                                                    .remove_circle,
                                                                color:
                                                                    Colors.red,
                                                                size: 16,
                                                              ),
                                                              onPressed: () {
                                                                controller
                                                                    .removeProductFromSelection(
                                                                      product['stok_history_id'],
                                                                    );
                                                                setState(() {});
                                                              },
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                  .toList(),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              const SizedBox(height: 16),
                            ],

                            // Keterangan field
                            TextFormField(
                              controller: keteranganController,
                              decoration: InputDecoration(
                                labelText: 'Keterangan',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                prefixIcon: const Icon(Icons.note_alt),
                                hintText:
                                    'Alasan waste (expired, rusak, tidak laku, dll)',
                              ),
                              maxLines: 3,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Keterangan harus diisi';
                                }
                                return null;
                              },
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                            ),
                            const SizedBox(height: 24),

                            // Action buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 12,
                                    ),
                                  ),
                                  child: const Text('Batal'),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed: () {
                                    if (formKey.currentState!.validate()) {
                                      if (waste == null) {
                                        // Create new waste
                                        if (controller
                                            .selectedProducts
                                            .isEmpty) {
                                          Get.snackbar(
                                            'Error',
                                            'Pilih minimal satu stok untuk di-waste',
                                          );
                                          return;
                                        }
                                        // Check if kode waste is available
                                        if (controller
                                            .nextKodeWaste
                                            .value
                                            .isEmpty) {
                                          Get.snackbar(
                                            'Error',
                                            'Kode waste belum ter-generate, silakan refresh',
                                          );
                                          return;
                                        }
                                        final data = {
                                          // Remove kode_waste from data since it's auto-generated on backend
                                          'products':
                                              controller.selectedProducts
                                                  .map(
                                                    (product) => {
                                                      'stok_history_id':
                                                          product['stok_history_id'],
                                                      'jumlah_waste':
                                                          product['jumlah_waste'],
                                                    },
                                                  )
                                                  .toList(),
                                          'keterangan':
                                              keteranganController.text,
                                        };
                                        controller.addWaste(data);
                                      } else {
                                        // Update existing waste
                                        final data = {
                                          'kode_waste': waste['kode_waste'],
                                          'jumlah_waste': waste['jumlah_waste'],
                                          'keterangan':
                                              keteranganController.text,
                                        };
                                        final id = int.tryParse(
                                          waste['id'].toString(),
                                        );
                                        if (id != null) {
                                          controller.updateWaste(id, data);
                                        } else {
                                          Get.snackbar(
                                            'Error',
                                            'ID waste tidak valid',
                                          );
                                        }
                                      }
                                      Navigator.of(context).pop();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    waste == null ? 'Tambah' : 'Update',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        );
      },
    );
  }

  void _showQuantityDialog(
    BuildContext context,
    Map<String, dynamic> stok,
    StateSetter setState,
  ) {
    final quantityController = TextEditingController(text: '1');
    final maxStok = int.tryParse(stok['stok'].toString()) ?? 0;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Jumlah Waste'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${stok['nama_roti']} - ${stok['rasa_roti']}'),
                Text('Stok tersedia: $maxStok pcs'),
                const SizedBox(height: 16),
                TextFormField(
                  controller: quantityController,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah Waste',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                  final quantity = int.tryParse(quantityController.text) ?? 0;
                  if (quantity > 0 && quantity <= maxStok) {
                    controller.addProductToSelection(stok);
                    controller.updateProductQuantity(stok['id'], quantity);
                    setState(() {});
                    Navigator.pop(context);
                  } else {
                    Get.snackbar(
                      'Error',
                      'Jumlah waste tidak valid (1-$maxStok)',
                    );
                  }
                },
                child: const Text('Tambah'),
              ),
            ],
          ),
    );
  }

  void _showEditQuantityDialog(
    BuildContext context,
    Map<String, dynamic> product,
    StateSetter setState,
  ) {
    final quantityController = TextEditingController(
      text: product['jumlah_waste'].toString(),
    );
    final maxStok = product['stok_tersedia'] as int;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Edit Jumlah Waste'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${product['nama_roti']} - ${product['rasa_roti']}'),
                Text('Stok tersedia: $maxStok pcs'),
                const SizedBox(height: 16),
                TextFormField(
                  controller: quantityController,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah Waste',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                  final quantity = int.tryParse(quantityController.text) ?? 0;
                  if (quantity > 0 && quantity <= maxStok) {
                    controller.updateProductQuantity(
                      product['stok_history_id'],
                      quantity,
                    );
                    setState(() {});
                    Navigator.pop(context);
                  } else {
                    Get.snackbar(
                      'Error',
                      'Jumlah waste tidak valid (1-$maxStok)',
                    );
                  }
                },
                child: const Text('Update'),
              ),
            ],
          ),
    );
  }
}
