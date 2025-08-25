import 'package:app_putri/app/modules/rotipodetail/views/rotipodetail_view.dart';
import 'package:app_putri/app/modules/rotipo/widgets/multiple_product_po_form.dart';
import 'package:app_putri/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sp_util/sp_util.dart';
import 'package:intl/intl.dart';

import '../controllers/rotipo_controller.dart';

class RotipoView extends StatefulWidget {
  const RotipoView({super.key});

  @override
  State<RotipoView> createState() => _RotipoViewState();
}

class _RotipoViewState extends State<RotipoView> {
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
  void initState() {
    super.initState();
    // Lock orientation to landscape only
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    // Kembalikan ke portrait saat keluar
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RotipoController>();
    final role = SpUtil.getString('role');
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.offAllNamed(Routes.DASHBOARD),
          tooltip: 'Kembali ke Dashboard',
        ),
        title: const Text('Data Purchase Orders'),
        centerTitle: true,
        backgroundColor: Colors.green,
        elevation: 2,
        actions: [
          // Pindahkan button tambah PO ke AppBar
          if (role == 'kepalatokokios')
            IconButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder:
                      (context) => const Dialog(child: MultipleProductPoForm()),
                );
              },
              icon: const Icon(Icons.add),
              tooltip: 'Tambah PO',
            ),
        ],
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
            final products =
                (poGroup['products'] is List && poGroup['products'] != null)
                    ? (poGroup['products'] as List)
                        .map((e) => Map<String, dynamic>.from(e as Map))
                        .toList()
                    : <Map<String, dynamic>>[];

            String statusStr = poGroup['status']?.toString() ?? '-';
            String statusLabel;
            Color statusColor;
            switch (statusStr) {
              case '0':
                statusLabel = 'Pending';
                statusColor = Colors.grey;
                break;
              case '1':
                statusLabel = 'Proses';
                statusColor = Colors.blue;
                break;
              case '2':
                statusLabel = 'Ditolak';
                statusColor = Colors.red;
                break;
              case '3':
                statusLabel = 'Delivery';
                statusColor = Colors.orange;
                break;
              case '4':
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
                                        poGroup['user_name'] ?? '-',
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
                                  '${products.length} Produk ',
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
                          // frontliner_name removed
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
                                // Edit PO - open form with existing data
                                // Set existing products to selected state
                                controller.clearSelectedProducts();
                                for (final product in products) {
                                  controller.addProductToSelection(
                                    {
                                      'id':
                                          product['roti_id'], // Perbaiki field ID
                                      'nama_roti': product['nama_roti'],
                                      'rasa_roti': product['rasa_roti'],
                                      'gambar_roti': product['gambar_roti'],
                                    },
                                    int.tryParse(
                                          product['jumlah_po']?.toString() ??
                                              '0',
                                        ) ??
                                        0,
                                  );
                                }

                                showDialog(
                                  context: context,
                                  builder:
                                      (context) => Dialog(
                                        child: MultipleProductPoForm(
                                          isEdit: true,
                                          poGroup: poGroup,
                                        ),
                                      ),
                                );
                              },
                              tooltip: 'Edit PO',
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                // Delete PO action
                                Get.dialog(
                                  AlertDialog(
                                    title: const Text('Konfirmasi Hapus'),
                                    content: Text(
                                      'Apakah Anda yakin ingin menghapus Purchase Order ${poGroup['kode_po']}?\n\n'
                                      'Semua ${products.length} produk dalam PO ini akan dihapus.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Get.back(),
                                        child: const Text('Batal'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () async {
                                          Get.back();

                                          // Show loading
                                          Get.dialog(
                                            const Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                            barrierDismissible: false,
                                          );

                                          try {
                                            // Delete all products in this group
                                            await controller.deleteRotiPo(
                                              poGroup['id']?.toString() ?? '',
                                            );

                                            Get.back(); // Close loading
                                            Get.snackbar(
                                              'Sukses',
                                              'PO berhasil dihapus',
                                              backgroundColor: Colors.green,
                                              colorText: Colors.white,
                                            );

                                            // Refresh data
                                            controller.fetchRotiPo();
                                          } catch (e) {
                                            Get.back(); // Close loading
                                            Get.snackbar(
                                              'Error',
                                              'Gagal menghapus PO: $e',
                                              backgroundColor: Colors.red,
                                              colorText: Colors.white,
                                            );
                                          }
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
                      // Buttons for kepala bakery - status pending
                      if (statusStr == '0' && role == 'kepalabakery') ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Get.dialog(
                                      AlertDialog(
                                        title: const Text('Konfirmasi'),
                                        content: const Text(
                                          'Proses Purchase Order ini?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Get.back(),
                                            child: const Text('Batal'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () {
                                              Get.back();
                                              final poId =
                                                  poGroup['id']?.toString() ??
                                                  '';
                                              if (poId.isNotEmpty) {
                                                controller.prosesPo(poId);
                                              }
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blue,
                                            ),
                                            child: const Text(
                                              'Proses',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.play_arrow,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'Proses',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Get.dialog(
                                      AlertDialog(
                                        title: const Text('Konfirmasi'),
                                        content: const Text(
                                          'Tolak Purchase Order ini?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Get.back(),
                                            child: const Text('Batal'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () {
                                              Get.back();
                                              final poId =
                                                  poGroup['id']?.toString() ??
                                                  '';
                                              if (poId.isNotEmpty) {
                                                controller.tolakPo(poId);
                                              }
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                            ),
                                            child: const Text(
                                              'Tolak',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'Tolak',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      // Button for kepala bakery - status proses
                      if (statusStr == '1' && role == 'kepalabakery') ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () {
                                  Get.dialog(
                                    AlertDialog(
                                      title: const Text('Konfirmasi'),
                                      content: const Text(
                                        'Kirim Purchase Order untuk delivery?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Get.back(),
                                          child: const Text('Batal'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () {
                                            Get.back();
                                            final poId =
                                                poGroup['id']?.toString() ?? '';
                                            if (poId.isNotEmpty) {
                                              controller.kirimPo(poId);
                                            }
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.orange,
                                          ),
                                          child: const Text(
                                            'Kirim',
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.send,
                                  color: Colors.white,
                                ),
                                label: const Text('Kirim'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      // Button for kepala toko kios - status delivery
                      if (statusStr == '3' && role == 'kepalatokokios') ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () {
                                  Get.dialog(
                                    AlertDialog(
                                      title: const Text('Konfirmasi'),
                                      content: const Text(
                                        'Terima Purchase Order yang telah dikirim?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Get.back(),
                                          child: const Text('Batal'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () {
                                            Get.back();
                                            final poId =
                                                poGroup['id']?.toString() ?? '';
                                            if (poId.isNotEmpty) {
                                              controller.selesaiRotiPo(poId);
                                            }
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                          ),
                                          child: const Text(
                                            'Selesai',
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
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
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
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
      // Hapus floatingActionButton karena sudah dipindah ke AppBar
    );
  }
}
