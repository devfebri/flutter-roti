import 'package:app_putri/app/modules/rotipodetail/views/rotipodetail_view.dart';
import 'package:app_putri/app/modules/rotipo/widgets/multiple_product_po_form.dart';
import 'package:app_putri/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sp_util/sp_util.dart';
import 'package:intl/intl.dart';

import '../controllers/rotipo_controller.dart';

class RotipoView extends GetView<RotipoController> {
  const RotipoView({super.key});

  String formatTanggal(String? tanggal) {
    if (tanggal == null || tanggal.isEmpty) return '-';
    try {
      final parsedDate = DateTime.parse(tanggal);
      return DateFormat('dd-MM-yyyy').format(parsedDate);
    } catch (e) {
      return '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lock orientation to portrait only
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    });

    final role = SpUtil.getString('role');
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.offAllNamed(Routes.DASHBOARD),
          tooltip: 'Kembali ke Dashboard',
        ),
        title: const Text('Data Purchase Order'),
        centerTitle: true,
        backgroundColor: Colors.green,
        elevation: 2,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.rotiPoList.isEmpty) {
          return const Center(child: Text('Data Purchase Order kosong'));
        }

        final groupedData = controller.groupedRotiPoList;

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: groupedData.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final poGroup = groupedData[index];
            final products = poGroup['products'] as List<Map<String, dynamic>>;

            String statusStr = poGroup['status']?.toString() ?? '-';
            String statusLabel;
            Color statusColor;
            switch (statusStr) {
              case '0':
                statusLabel = 'Proses';
                statusColor = Colors.blue;
                break;
              case '1':
                statusLabel = 'Delivery';
                statusColor = Colors.orange;
                break;
              case '2':
                statusLabel = 'Selesai';
                statusColor = Colors.green;
                break;
              default:
                statusLabel = statusStr;
                statusColor = Colors.black87;
            }

            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Get.to(() => RotipodetailView(poGroup: poGroup)),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with PO Code and Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  poGroup['kode_po'] ?? '-',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.green,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.person,
                                      color: Colors.green,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        poGroup['name'] ?? '-',
                                        style: const TextStyle(
                                          color: Colors.black54,
                                          fontSize: 13,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: statusColor, width: 1),
                            ),
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Products Summary
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.shopping_bag_outlined,
                                  color: Colors.green,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${products.length} Produk • Total: ${poGroup['total_quantity']} Item',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Product List
                            ...products.asMap().entries.map((entry) {
                              final productIndex = entry.key;
                              final product = entry.value;

                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom:
                                      productIndex < products.length - 1
                                          ? 8
                                          : 0,
                                ),
                                child: Row(
                                  children: [
                                    // Product Image
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child:
                                          product['gambar_roti'] != null &&
                                                  product['gambar_roti']
                                                      .toString()
                                                      .isNotEmpty
                                              ? Image.network(
                                                'https://webputri.padepokan-it.my.id/public/${product['gambar_roti']}',
                                                width: 50,
                                                height: 50,
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) => Container(
                                                      width: 50,
                                                      height: 50,
                                                      color: Colors.grey[300],
                                                      child: const Icon(
                                                        Icons.broken_image,
                                                        size: 25,
                                                      ),
                                                    ),
                                              )
                                              : Container(
                                                width: 50,
                                                height: 50,
                                                color: Colors.grey[200],
                                                child: const Icon(
                                                  Icons.image,
                                                  size: 25,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                    ),
                                    const SizedBox(width: 12),

                                    // Product Info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${product['nama_roti'] ?? '-'} - ${product['rasa_roti'] ?? '-'}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Qty: ${product['jumlah_po'] ?? '-'}',
                                            style: const TextStyle(
                                              color: Colors.black54,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Date and Frontliner info
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  color: Colors.green,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  formatTanggal(poGroup['tanggal_order']),
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (poGroup['frontliner_name'] != null)
                            Expanded(
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.person_outline,
                                    color: Colors.green,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      poGroup['frontliner_name'] ?? '-',
                                      style: const TextStyle(
                                        color: Colors.black54,
                                        fontSize: 13,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Action Buttons (only if needed)
                      if (statusStr == '0' && role == 'kepalatokokios') ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                // Edit PO action - could navigate to edit form
                                // Using the PO ID from new structure
                                print('Edit PO ID: ${poGroup['id']}');
                                Get.snackbar(
                                  'Info',
                                  'Edit PO feature coming soon',
                                  backgroundColor: Colors.blue.withOpacity(0.2),
                                );
                              },
                              tooltip: 'Edit PO',
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                // Delete PO action - use PO ID not individual item IDs
                                Get.dialog(
                                  AlertDialog(
                                    title: const Text('Konfirmasi'),
                                    content: Text(
                                      'Apakah Anda yakin ingin menghapus Purchase Order ${poGroup['kode_po']}?\n\nSemua produk dalam PO ini akan dihapus.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Get.back(),
                                        child: const Text('Batal'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          Get.back();
                                          // Delete entire PO using PO ID
                                          controller.deleteRotiPo(
                                            poGroup['id']?.toString() ?? '',
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                        ),
                                        child: const Text(
                                          'Hapus',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              tooltip: 'Hapus PO',
                            ),
                          ],
                        ),
                      ],
                      if (statusStr == '0' && role == 'kepalabakery') ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                Get.dialog(
                                  AlertDialog(
                                    title: const Text('Konfirmasi'),
                                    content: Text(
                                      'Ubah status PO ${poGroup['kode_po']} menjadi "Delivery"?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Get.back(),
                                        child: const Text('Batal'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          Get.back();
                                          // Update status for entire PO
                                          controller.accRotiPo(
                                            poGroup['id']?.toString() ?? '',
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.orange,
                                        ),
                                        child: const Text(
                                          'Kirim',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(Icons.send, color: Colors.white),
                              label: const Text('Kirim'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (statusStr == '1' && role == 'kepalatokokios') ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                Get.dialog(
                                  AlertDialog(
                                    title: const Text('Konfirmasi'),
                                    content: Text(
                                      'Ubah status PO ${poGroup['kode_po']} menjadi "Selesai"?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Get.back(),
                                        child: const Text('Batal'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          Get.back();
                                          // Complete entire PO
                                          controller.selesaiRotiPo(
                                            poGroup['id']?.toString() ?? '',
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                        ),
                                        child: const Text(
                                          'Selesai',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.check,
                                color: Colors.white,
                              ),
                              label: const Text('Selesai'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton:
          role == 'kepalatokokios'
              ? FloatingActionButton.extended(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder:
                        (context) =>
                            const Dialog(child: MultipleProductPoForm()),
                  );
                },
                label: const Text('Tambah PO'),
                icon: const Icon(Icons.add),
                backgroundColor: Colors.green,
              )
              : null,
    );
  }
}
