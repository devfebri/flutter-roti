import 'dart:io' as io;
import 'package:app_putri/app/modules/rotidetail/views/rotidetail_view.dart';
import 'package:app_putri/app/routes/app_pages.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sp_util/sp_util.dart';
import 'package:flutter/services.dart';

import '../controllers/roti_controller.dart';

class RotiView extends GetView<RotiController> {
  const RotiView({super.key});

  String formatRupiah(dynamic number) {
    if (number == null) return '-';
    try {
      final n = int.parse(number.toString());
      return 'Rp ${n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
    } catch (_) {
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

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.offAllNamed(Routes.DASHBOARD),
          tooltip: 'Kembali ke Dashboard',
        ),
        title: const Text('Data Roti'),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.rotiList.isEmpty) {
          return const Center(child: Text('Data roti kosong'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.rotiList.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final roti = controller.rotiList[index];
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Get.to(() => RotidetailView(roti: roti));
              },
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child:
                            roti['gambar_roti'] != null &&
                                    roti['gambar_roti'].toString().isNotEmpty
                                ? Image.network(
                                  'https://webputri.padepokan-it.my.id/public/${roti['gambar_roti']}',
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) => Container(
                                        width: 70,
                                        height: 70,
                                        color: Colors.grey[300],
                                        child: const Icon(
                                          Icons.broken_image,
                                          size: 40,
                                        ),
                                      ),
                                )
                                : Container(
                                  width: 70,
                                  height: 70,
                                  color: Colors.grey[200],
                                  child: const Icon(
                                    Icons.image,
                                    size: 40,
                                    color: Colors.grey,
                                  ),
                                ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              roti['nama_roti'] ?? 'Tanpa Nama',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              roti['rasa_roti'] ?? '-',
                              style: const TextStyle(color: Colors.black54),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              formatRupiah(roti['harga_roti']),
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              roti['deskripsi_roti'] ?? '-',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 13,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (SpUtil.getString('role')?.toLowerCase() != 'pimpinan')
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed:
                                  () => _showRotiForm(context, roti: roti),
                              tooltip: 'Edit',
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed:
                                  // () => controller.deleteRoti(roti['id']),
                                  () => _showDeleteConfirmation(roti),
                              tooltip: 'Hapus',
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showRotiForm(context),
        backgroundColor: Colors.green,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Roti'),
        elevation: 4,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  void rotidetail(BuildContext context) {
    SpUtil.clear();
    Get.offAllNamed(Routes.ROTIDETAIL);
  }

  // Show delete confirmation dialog
  void _showDeleteConfirmation(Map<String, dynamic> rotiId) {
    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Apakah Anda yakin ingin menghapus Roti ini?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteRoti(rotiId['id']);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showRotiForm(BuildContext context, {Map<String, dynamic>? roti}) {
    final namaController = TextEditingController(
      text: roti?['nama_roti'] ?? '',
    );
    final rasacontroller = TextEditingController(
      text: roti?['rasa_roti'] ?? '',
    );
    final hargaController = TextEditingController(
      text: roti?['harga_roti']?.toString() ?? '',
    );
    final deskripsiController = TextEditingController(
      text: roti?['deskripsi_roti'] ?? '',
    );

    io.File? selectedImage;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder:
              (context, setState) => AlertDialog(
                title: Text(roti == null ? 'Tambah Roti' : 'Edit Roti'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () async {
                          if (io.Platform.isWindows) {
                            final typeGroup = XTypeGroup(
                              label: 'images',
                              extensions: ['jpg', 'png', 'jpeg'],
                            );
                            final file = await openFile(
                              acceptedTypeGroups: [typeGroup],
                            );
                            if (file != null) {
                              setState(() {
                                selectedImage = io.File(file.path);
                              });
                            }
                          } else {
                            final picker = ImagePicker();
                            final pickedFile = await picker.pickImage(
                              source: ImageSource.gallery,
                            );
                            if (pickedFile != null) {
                              setState(() {
                                selectedImage = io.File(pickedFile.path);
                              });
                            }
                          }
                        },
                        child:
                            selectedImage != null
                                ? Image.file(selectedImage!, height: 100)
                                : Container(
                                  height: 100,
                                  width: double.infinity,
                                  color: Colors.grey[200],
                                  child: const Icon(Icons.camera_alt, size: 40),
                                ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: namaController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Roti',
                        ),
                      ),
                      TextField(
                        controller: rasacontroller,
                        decoration: const InputDecoration(labelText: 'Rasa'),
                        keyboardType: TextInputType.text,
                      ),
                      TextField(
                        controller: hargaController,
                        decoration: const InputDecoration(labelText: 'Harga'),
                        keyboardType: TextInputType.number,
                      ),
                      TextField(
                        controller: deskripsiController,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi',
                        ),
                        keyboardType: TextInputType.text,
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final data = {
                        'nama_roti': namaController.text,
                        'harga_roti': int.tryParse(hargaController.text) ?? 0,
                        'rasa_roti': rasacontroller.text,
                        'deskripsi_roti': deskripsiController.text,
                      };
                      if (roti == null) {
                        controller.addRoti(data, imageFile: selectedImage);
                      } else {
                        controller.updateRoti(
                          roti['id'],
                          data,
                          imageFile: selectedImage,
                        );
                      }
                      Navigator.pop(context);
                    },
                    child: Text(roti == null ? 'Tambah' : 'Update'),
                  ),
                ],
              ),
        );
      },
    );
  }
}
