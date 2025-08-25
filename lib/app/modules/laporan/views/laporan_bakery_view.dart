import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/laporan_controller.dart';

class LaporanBakeryView extends StatefulWidget {
  const LaporanBakeryView({super.key});

  @override
  State<LaporanBakeryView> createState() => _LaporanBakeryViewState();
}

class _LaporanBakeryViewState extends State<LaporanBakeryView> {
  final LaporanController controller = Get.find<LaporanController>();

  Future<void> _selectTanggalMulai(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: controller.tanggalMulai.value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      controller.setTanggalMulai(picked);
    }
  }

  Future<void> _selectTanggalSelesai(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: controller.tanggalSelesai.value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      controller.setTanggalSelesai(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
          tooltip: 'Kembali',
        ),
        title: const Text(
          'Laporan Purchase Order',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filter Section
              _buildFilterSection(),
              const SizedBox(height: 20),

              // Purchase Order Report Content
              _buildPurchaseOrderReport(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildFilterSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filter Laporan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Periode Tanggal
            const Text(
              'Periode Tanggal:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),

            // Tanggal Mulai dan Selesai
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectTanggalMulai(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16),
                          const SizedBox(width: 8),
                          Obx(
                            () => Text(
                              controller.tanggalMulai.value != null
                                  ? '${controller.tanggalMulai.value!.day}/${controller.tanggalMulai.value!.month}/${controller.tanggalMulai.value!.year}'
                                  : 'Tanggal Mulai',
                              style: TextStyle(
                                color:
                                    controller.tanggalMulai.value != null
                                        ? Colors.black
                                        : Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text('s/d'),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectTanggalSelesai(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16),
                          const SizedBox(width: 8),
                          Obx(
                            () => Text(
                              controller.tanggalSelesai.value != null
                                  ? '${controller.tanggalSelesai.value!.day}/${controller.tanggalSelesai.value!.month}/${controller.tanggalSelesai.value!.year}'
                                  : 'Tanggal Selesai',
                              style: TextStyle(
                                color:
                                    controller.tanggalSelesai.value != null
                                        ? Colors.black
                                        : Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: controller.loadPurchaseOrderReport,
                    icon: const Icon(Icons.search, color: Colors.white),
                    label: const Text(
                      'Tampilkan',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: controller.refreshReport,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: const Text(
                    'Refresh',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPurchaseOrderReport() {
    if (controller.purchaseOrderData.isEmpty) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Padding(
          padding: EdgeInsets.all(32),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'Belum ada data Purchase Order',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                SizedBox(height: 8),
                Text(
                  'Silakan pilih periode dan klik "Tampilkan"',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final poData = controller.purchaseOrderData['po_list'] as List? ?? [];
    final summary = controller.purchaseOrderData['summary'] as Map? ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary Card
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ringkasan Laporan PO (${controller.periodeDisplayText})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildSummaryItem(
                  'Total Item PO',
                  '${summary['total_item_po'] ?? 0}',
                  Icons.shopping_cart,
                ),
                _buildSummaryItem(
                  'Total Nilai',
                  controller.formatCurrency(summary['total_nilai']),
                  Icons.monetization_on,
                ),
                _buildSummaryItem(
                  'Jumlah PO',
                  '${summary['jumlah_po'] ?? 0}',
                  Icons.receipt_long,
                ),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatusCount(
                        'Pending',
                        summary['po_pending'] ?? 0,
                        Colors.orange,
                      ),
                    ),
                    Expanded(
                      child: _buildStatusCount(
                        'Delivery',
                        summary['po_delivery'] ?? 0,
                        Colors.blue,
                      ),
                    ),
                    Expanded(
                      child: _buildStatusCount(
                        'Selesai',
                        summary['po_selesai'] ?? 0,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16), // Detail List
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Detail Purchase Order',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: controller.exportPurchaseOrderPdf,
                  icon: const Icon(Icons.picture_as_pdf, size: 16),
                  label: const Text('Export PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Total ${poData.length} item(s)',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: MaterialStateColor.resolveWith(
                (states) => Colors.grey[100]!,
              ),
              columns: const [
                DataColumn(label: Text('#')),
                DataColumn(label: Text('Kode PO')),
                DataColumn(label: Text('Roti')),
                DataColumn(label: Text('User')),
                DataColumn(label: Text('Jumlah')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Tanggal Order')),
                DataColumn(label: Text('Total Nilai')),
              ],
              rows:
                  poData.asMap().entries.map<DataRow>((entry) {
                    final index = entry.key;
                    final po = entry.value;
                    final isEven = index % 2 == 0;

                    return DataRow(
                      color: MaterialStateColor.resolveWith(
                        (states) => isEven ? Colors.white : Colors.grey[50]!,
                      ),
                      cells: [
                        DataCell(Text('${index + 1}')),
                        DataCell(Text(po['kode_po']?.toString() ?? '')),
                        DataCell(
                          Text('${po['nama_roti']} - ${po['rasa_roti']}'),
                        ),
                        DataCell(Text(po['user_name']?.toString() ?? '')),
                        DataCell(Text('${po['jumlah_po']} pcs')),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                po['status'],
                              ).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _getStatusText(po['status']),
                              style: TextStyle(
                                color: _getStatusColor(po['status']),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Text(controller.formatDate(po['tanggal_order'])),
                        ),
                        DataCell(
                          Text(
                            controller.formatCurrency(po['total_nilai']),
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.green),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 14)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCount(String label, dynamic count, Color color) {
    int countInt = 0;
    if (count is int) {
      countInt = count;
    } else if (count is String) {
      countInt = int.tryParse(count) ?? 0;
    } else if (count != null) {
      countInt = int.tryParse(count.toString()) ?? 0;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            '$countInt',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }

  Color _getStatusColor(dynamic status) {
    int statusInt = 0;
    if (status is int) {
      statusInt = status;
    } else if (status is String) {
      statusInt = int.tryParse(status) ?? 0;
    }

    switch (statusInt) {
      case 0:
        return Colors.orange;
      case 1:
        return Colors.blue;
      case 2:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(dynamic status) {
    int statusInt = 0;
    if (status is int) {
      statusInt = status;
    } else if (status is String) {
      statusInt = int.tryParse(status) ?? 0;
    }

    switch (statusInt) {
      case 0:
        return 'Pending';
      case 1:
        return 'Delivery';
      case 2:
        return 'Selesai';
      default:
        return 'Unknown';
    }
  }
}
