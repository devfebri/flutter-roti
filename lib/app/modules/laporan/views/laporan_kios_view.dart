import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/laporan_controller.dart';

class LaporanKiosView extends StatefulWidget {
  const LaporanKiosView({super.key});

  @override
  State<LaporanKiosView> createState() => _LaporanKiosViewState();
}

class _LaporanKiosViewState extends State<LaporanKiosView> {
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
          'Laporan',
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

              // Dashboard Stats Section
              _buildDashboardStats(),
              const SizedBox(height: 20),

              // Report Content
              _buildReportContent(),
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
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Tipe Laporan
            Row(
              children: [
                const Text(
                  'Tipe: ',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Obx(
                    () => DropdownButton<String>(
                      value: controller.selectedLaporanType.value,
                      isExpanded: true,
                      items:
                          controller.laporanTypeOptions
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(
                                    controller.getLaporanTypeDisplayText(type),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (value) {
                        if (value != null) controller.changeLaporanType(value);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Periode Tanggal
            const SizedBox(height: 12),
            const Text(
              'Periode Tanggal:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),

            // Tanggal Mulai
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
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: controller.loadReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Tampilkan Laporan',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardStats() {
    return Obx(() {
      final stats = controller.dashboardStats;
      if (stats.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Statistik Singkat',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Waste Hari Ini',
                  '${stats['waste_stats']?['today'] ?? 0} item',
                  Icons.delete_outline,
                  Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'PO Hari Ini',
                  '${stats['po_stats']?['today'] ?? 0} order',
                  Icons.shopping_cart,
                  Colors.blue,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportContent() {
    return Obx(() {
      switch (controller.selectedLaporanType.value) {
        case 'waste':
          return _buildWasteReport();
        case 'purchase_order':
          return _buildPurchaseOrderReport();
        case 'penjualan':
          return _buildPenjualanReport();
        case 'penjualan_tertinggi':
          return _buildPenjualanTertinggiReport();
        case 'penjualan_terendah':
          return _buildPenjualanTerendahReport();
        default:
          return _buildWasteReport();
      }
    });
  }

  Widget _buildWasteReport() {
    return Obx(() {
      final data = controller.wasteReportData;
      if (data.isEmpty) {
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Belum ada data laporan waste. Silakan pilih filter dan klik "Tampilkan Laporan".',
              textAlign: TextAlign.center,
            ),
          ),
        );
      }

      final summary = data['summary'] ?? {};
      final wasteList = data['waste_list'] ?? [];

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
                    'Ringkasan Laporan Waste (${controller.periodeDisplayText})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryItem(
                    'Total Item Waste',
                    '${summary['total_item_waste'] ?? 0}',
                    Icons.delete_outline,
                  ),
                  _buildSummaryItem(
                    'Total Kerugian',
                    controller.formatCurrency(summary['total_kerugian']),
                    Icons.money_off,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Detail List
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Detail Transaksi Waste',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.download),
                    onPressed: () => controller.exportWastePdf(),
                    tooltip: 'Export PDF',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Total ${wasteList.length} item(s)',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Card(
            child:
                wasteList.isEmpty
                    ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Tidak ada data waste',
                        textAlign: TextAlign.center,
                      ),
                    )
                    : Column(
                      children: [
                        _buildWasteTable(wasteList),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Total: ${wasteList.length} transaksi waste',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
          ),
        ],
      );
    });
  }

  Widget _buildPurchaseOrderReport() {
    return Obx(() {
      final data = controller.poReportData;
      if (data.isEmpty) {
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Belum ada data laporan PO. Silakan pilih filter dan klik "Tampilkan Laporan".',
              textAlign: TextAlign.center,
            ),
          ),
        );
      }

      final summary = data['summary'] ?? {};
      final poList = data['po_list'] ?? [];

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
                    'Ringkasan Laporan Purchase Order (${controller.periodeDisplayText})',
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
                    Icons.attach_money,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Detail List
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Detail Purchase Order',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.download),
                    onPressed: () => controller.exportPurchaseOrderPdf(),
                    tooltip: 'Export PDF',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Total ${poList.length} item(s)',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Card(
            child:
                poList.isEmpty
                    ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Tidak ada data PO',
                        textAlign: TextAlign.center,
                      ),
                    )
                    : Column(
                      children: [
                        _buildPOTable(poList),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Total: ${poList.length} purchase order',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
          ),
        ],
      );
    });
  }

  Widget _buildSummaryItem(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 14)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildPenjualanReport() {
    return Obx(() {
      final data = controller.penjualanReportData;
      print('Penjualan Report Data: $data'); // Debug print

      if (data.isEmpty) {
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Belum ada data penjualan.\nSilakan pilih periode dan klik "Tampilkan Laporan".',
              textAlign: TextAlign.center,
            ),
          ),
        );
      }

      final summary = data['summary'] ?? {};
      final penjualanList = data['penjualan_list'] ?? [];
      print('Penjualan List: $penjualanList'); // Debug print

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
                    'Ringkasan Laporan Penjualan (${controller.periodeDisplayText})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryItem(
                    'Total Penjualan',
                    controller.formatCurrency(summary['total_penjualan']),
                    Icons.attach_money,
                  ),
                  _buildSummaryItem(
                    'Total Item Terjual',
                    '${summary['total_item_terjual'] ?? 0}',
                    Icons.inventory,
                  ),
                  _buildSummaryItem(
                    'Jumlah Transaksi',
                    '${summary['jumlah_transaksi'] ?? 0}',
                    Icons.receipt,
                  ),
                  _buildSummaryItem(
                    'Rata-rata per Transaksi',
                    controller.formatCurrency(
                      summary['rata_rata_per_transaksi'],
                    ),
                    Icons.trending_up,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Detail List
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Detail Penjualan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.download),
                    onPressed: () => controller.exportPenjualanPdf(),
                    tooltip: 'Export PDF',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Total ${penjualanList.length} item(s)',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Card(
            child:
                penjualanList.isEmpty
                    ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Tidak ada data penjualan',
                        textAlign: TextAlign.center,
                      ),
                    )
                    : Column(
                      children: [
                        _buildPenjualanTable(penjualanList),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Total: ${penjualanList.length} transaksi penjualan',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
          ),
        ],
      );
    });
  }

  // Table for Waste Report
  Widget _buildWasteTable(List<dynamic> wasteList) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
          columnSpacing: 20,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          columns: const [
            DataColumn(
              label: Text('No.', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text(
                'Kode',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Produk',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Jumlah',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Tanggal',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Kerugian',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
          rows:
              wasteList
                  .asMap()
                  .map<int, DataRow>((index, waste) {
                    return MapEntry(
                      index,
                      DataRow(
                        color: MaterialStateProperty.all(
                          index % 2 == 0 ? Colors.white : Colors.grey[50],
                        ),
                        cells: [
                          DataCell(Text('${index + 1}')),
                          DataCell(Text(waste['kode_waste'] ?? 'N/A')),
                          DataCell(
                            Text(
                              '${waste['nama_roti'] ?? 'N/A'} - ${waste['rasa_roti'] ?? ''}',
                            ),
                          ),
                          DataCell(Text('${waste['jumlah_waste'] ?? 0}')),
                          DataCell(
                            Text(
                              _formatDatePO(
                                waste['tanggal_stok'] ??
                                    waste['created_at'] ??
                                    waste['tanggal'],
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              controller.formatCurrency(
                                waste['total_kerugian'],
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  })
                  .values
                  .toList(),
        ),
      ),
    );
  }

  // Table for Purchase Order Report
  Widget _buildPOTable(List<dynamic> poList) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
          columnSpacing: 20,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          columns: const [
            DataColumn(
              label: Text('No.', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text(
                'Kode PO',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Nama Toko',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Produk',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Jumlah',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Tanggal Order',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Total Nilai',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
          rows:
              poList
                  .asMap()
                  .map<int, DataRow>((index, po) {
                    return MapEntry(
                      index,
                      DataRow(
                        color: MaterialStateProperty.all(
                          index % 2 == 0 ? Colors.white : Colors.grey[50],
                        ),
                        cells: [
                          DataCell(Text('${index + 1}')),
                          DataCell(Text(po['kode_po'] ?? 'N/A')),
                          DataCell(Text(po['user_name'] ?? 'N/A')),
                          DataCell(
                            Text(
                              '${po['nama_roti'] ?? 'N/A'} - ${po['rasa_roti'] ?? ''}',
                            ),
                          ),
                          DataCell(Text('${po['jumlah_po'] ?? 0}')),
                          DataCell(
                            Text(
                              _formatDatePO(
                                po['tanggal_order'] ??
                                    po['created_at'] ??
                                    po['tanggal_po'],
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              controller.formatCurrency(po['total_nilai']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  })
                  .values
                  .toList(),
        ),
      ),
    );
  }

  // Table for Penjualan Report
  Widget _buildPenjualanTable(List<dynamic> penjualanList) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
          columnSpacing: 20,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          columns: const [
            DataColumn(
              label: Text('No.', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text(
                'Kode Transaksi',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Customer',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
           
            DataColumn(
              label: Text(
                'Tanggal',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Kasir',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            
            DataColumn(
              label: Text(
                'Produk',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
             DataColumn(
              label: Text(
                'Total Item',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Total Harga',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
          rows:
              penjualanList
                  .asMap()
                  .map<int, DataRow>((index, penjualan) {
                    // Hitung total item dari transaksi_roti
                    final transaksiRoti = penjualan['transaksi_roti'] ?? [];
                    int totalItem = 0;
                    if (transaksiRoti is List) {
                      totalItem = transaksiRoti.fold(0, (sum, item) {
                        final jumlah =
                            int.tryParse(item['jumlah'].toString()) ?? 0;
                        return sum + jumlah;
                      });
                    }

                    return MapEntry(
                      index,
                      DataRow(
                        color: MaterialStateProperty.all(
                          index % 2 == 0 ? Colors.white : Colors.grey[50],
                        ),
                        cells: [
                          DataCell(Text('${index + 1}')),
                          DataCell(
                            Text(
                              penjualan['kode_transaksi']?.toString() ??
                                  'TRX${penjualan['id']?.toString() ?? 'N/A'}',
                            ),
                          ),
                          DataCell(
                            Text(
                              penjualan['nama_customer']?.toString() ??
                                  'Customer',
                            ),
                          ),
                          
                          DataCell(
                            Text(
                              _formatDatePO(
                                penjualan['tanggal_transaksi'] ??
                                    penjualan['created_at'] ??
                                    penjualan['tanggal'],
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              penjualan['user']?['name']?.toString() ??
                                  penjualan['nama_user']?.toString() ??
                                  'N/A',
                            ),
                          ),
                          DataCell(
                            GestureDetector(
                              onTap: () => _showProdukDetail(context, transaksiRoti),
                              child: Container(
                                width: 180,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        transaksiRoti.isNotEmpty && transaksiRoti is List
                                            ? () {
                                                if (transaksiRoti.length == 1) {
                                                  final item = transaksiRoti[0];
                                                  final namaRoti = item['nama_roti']?.toString() ?? 
                                                      item['roti']?['nama_roti']?.toString() ?? 'Produk';
                                                  final rasaRoti = item['rasa_roti']?.toString() ?? 
                                                      item['roti']?['rasa_roti']?.toString() ?? '';
                                                  final jumlah = item['jumlah']?.toString() ?? '0';
                                                  return '$namaRoti${rasaRoti.isNotEmpty ? ' ($rasaRoti)' : ''} x$jumlah';
                                                } else {
                                                  return '${transaksiRoti.length} produk';
                                                }
                                              }()
                                            : 'N/A',
                                        style: const TextStyle(fontSize: 12),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (transaksiRoti.isNotEmpty && transaksiRoti is List && transaksiRoti.length > 1)
                                      const Icon(
                                        Icons.info_outline,
                                        size: 16,
                                        color: Colors.blue,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          DataCell(Text('$totalItem item')),
                          DataCell(
                            Text(
                              controller.formatCurrency(
                                penjualan['total_harga'] ??
                                    penjualan['total'] ??
                                    0,
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  })
                  .values
                  .toList(),
        ),
      ),
    );
  }

  Widget _buildPenjualanTertinggiReport() {
    return Obx(() {
      final data = controller.penjualanTertinggiReportData;
      if (data.isEmpty) {
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Belum ada data penjualan tertinggi.\nSilakan pilih periode dan klik "Tampilkan Laporan".',
              textAlign: TextAlign.center,
            ),
          ),
        );
      }

      final summary = data['summary'] ?? {};
      final penjualanList = data['penjualan_list'] ?? [];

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
                    'Ringkasan Laporan Penjualan Tertinggi (${controller.periodeDisplayText})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryItem(
                    'Total Penjualan Tertinggi',
                    controller.formatCurrency(summary['total_penjualan']),
                    Icons.trending_up,
                  ),
                  _buildSummaryItem(
                    'Item Terlaris',
                    '${summary['total_item_terjual'] ?? 0}',
                    Icons.inventory,
                  ),
                  _buildSummaryItem(
                    'Transaksi Terbanyak',
                    '${summary['jumlah_transaksi'] ?? 0}',
                    Icons.receipt,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Detail List
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Detail Penjualan Tertinggi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.download),
                    onPressed: () => controller.exportPenjualanTertinggiPdf(),
                    tooltip: 'Export PDF',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Total ${penjualanList.length} item(s)',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Card(
            child:
                penjualanList.isEmpty
                    ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Tidak ada data penjualan tertinggi',
                        textAlign: TextAlign.center,
                      ),
                    )
                    : Column(
                      children: [
                        _buildPenjualanTable(penjualanList),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Total: ${penjualanList.length} transaksi penjualan tertinggi',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
          ),
        ],
      );
    });
  }

  Widget _buildPenjualanTerendahReport() {
    return Obx(() {
      final data = controller.penjualanTerendahReportData;
      if (data.isEmpty) {
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Belum ada data penjualan terendah.\nSilakan pilih periode dan klik "Tampilkan Laporan".',
              textAlign: TextAlign.center,
            ),
          ),
        );
      }

      final summary = data['summary'] ?? {};
      final penjualanList = data['penjualan_list'] ?? [];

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
                    'Ringkasan Laporan Penjualan Terendah (${controller.periodeDisplayText})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryItem(
                    'Total Penjualan Terendah',
                    controller.formatCurrency(summary['total_penjualan']),
                    Icons.trending_down,
                  ),
                  _buildSummaryItem(
                    'Item Terdikit',
                    '${summary['total_item_terjual'] ?? 0}',
                    Icons.inventory,
                  ),
                  _buildSummaryItem(
                    'Transaksi Tersedikit',
                    '${summary['jumlah_transaksi'] ?? 0}',
                    Icons.receipt,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Detail List
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Detail Penjualan Terendah',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.download),
                    onPressed: () => controller.exportPenjualanTerendahPdf(),
                    tooltip: 'Export PDF',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Total ${penjualanList.length} item(s)',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Card(
            child:
                penjualanList.isEmpty
                    ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Tidak ada data penjualan terendah',
                        textAlign: TextAlign.center,
                      ),
                    )
                    : Column(
                      children: [
                        _buildPenjualanTable(penjualanList),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Total: ${penjualanList.length} transaksi penjualan terendah',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
          ),
        ],
      );
    });
  }

  String _formatDatePO(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      print('Error parsing date: $dateString - $e');
      return dateString; // Return original string if parsing fails
    }
  }

  void _showProdukDetail(BuildContext context, List<dynamic> transaksiRoti) {
    if (transaksiRoti.isEmpty) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Detail Produk'),
          content: Container(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: transaksiRoti.length,
              itemBuilder: (context, index) {
                final item = transaksiRoti[index];
                final namaRoti = item['nama_roti']?.toString() ?? 
                    item['roti']?['nama_roti']?.toString() ?? 'Produk';
                final rasaRoti = item['rasa_roti']?.toString() ?? 
                    item['roti']?['rasa_roti']?.toString() ?? '';
                final jumlah = item['jumlah']?.toString() ?? '0';
                final hargaSatuan = controller.formatCurrency(
                  item['harga_satuan'] ?? 0
                );
                final totalNilaiItem = controller.formatCurrency(
                  item['total_nilai_item'] ?? 0
                );

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$namaRoti${rasaRoti.isNotEmpty ? ' ($rasaRoti)' : ''}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Jumlah: $jumlah'),
                            Text('@ $hargaSatuan'),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Subtotal: $totalNilaiItem',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }
}
