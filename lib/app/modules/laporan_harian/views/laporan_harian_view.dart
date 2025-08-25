import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/laporan_harian_controller.dart';

class LaporanHarianView extends GetView<LaporanHarianController> {
  const LaporanHarianView({Key? key}) : super(key: key);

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Laporan Penjualan',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Obx(
              () => Text(
                controller.getPeriodeTitle(),
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _showDatePicker(context),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: controller.loadLaporan,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Periode Selector
                _buildPeriodeSelector(),

                const SizedBox(height: 16),

                // Ringkasan Statistik
                _buildStatistikCard(),

                const SizedBox(height: 16),

                // Daftar Transaksi
                _buildTransaksiSection(),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildPeriodeSelector() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.date_range, color: Colors.blue[700], size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Pilih Periode',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Obx(
              () => Row(
                children: [
                  Expanded(
                    child: _buildPeriodeChip(
                      'Harian',
                      PeriodeLaporan.harian,
                      controller.selectedPeriode.value == PeriodeLaporan.harian,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildPeriodeChip(
                      'Mingguan',
                      PeriodeLaporan.mingguan,
                      controller.selectedPeriode.value ==
                          PeriodeLaporan.mingguan,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildPeriodeChip(
                      'Bulanan',
                      PeriodeLaporan.bulanan,
                      controller.selectedPeriode.value ==
                          PeriodeLaporan.bulanan,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodeChip(
    String label,
    PeriodeLaporan periode,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: () => controller.changePeriode(periode),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[600] : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Future<void> _showDatePicker(BuildContext context) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: controller.selectedDate.value,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (selectedDate != null) {
      controller.changeDate(selectedDate);
    }
  }

  Widget _buildStatistikCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: Colors.green[700], size: 24),
                const SizedBox(width: 8),
                Obx(
                  () => Text(
                    _getRingkasanTitle(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Grid Statistik
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildStatCard(
                  'Total Transaksi',
                  controller.totalTransaksi.value.toString(),
                  Icons.receipt_long,
                  Colors.blue,
                ),
                _buildStatCard(
                  'Total Pendapatan',
                  'Rp ${controller.formatCurrency(controller.totalPendapatan.value)}',
                  Icons.attach_money,
                  Colors.green,
                ),
                _buildStatCard(
                  'Jumlah Customer',
                  controller.jumlahCustomer.value.toString(),
                  Icons.people,
                  Colors.orange,
                ),
                _buildStatCard(
                  'Produk Terlaris',
                  controller.produkTerlaris.value,
                  Icons.star,
                  Colors.purple,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    MaterialColor color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color[200]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color[700], size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: color[700],
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color[800],
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransaksiSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.list_alt, color: Colors.blue[700], size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Detail Transaksi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (controller.transaksiList.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.receipt_long, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada transaksi hari ini',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  // Action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.download),
                        onPressed: () => _exportTransaksiToCSV(),
                        tooltip: 'Export PDF',
                      ),
                    ],
                  ),
                  // Tabel transaksi
                  _buildTransaksiTable(),
                  const SizedBox(height: 8),
                  Text(
                    'Total: ${controller.transaksiList.length} transaksi',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  // Tabel untuk transaksi
  Widget _buildTransaksiTable() {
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
                'Customer',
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
              label: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text(
                'Total',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Pembayaran',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Waktu',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
          rows:
              controller.transaksiList
                  .asMap()
                  .map<int, DataRow>((index, transaksi) {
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
                              transaksi['nama_customer']?.toString() ?? 'N/A',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              transaksi['roti']?['nama']?.toString() ??
                                  transaksi['nama_roti']?.toString() ??
                                  'N/A',
                            ),
                          ),
                          DataCell(Text('${transaksi['jumlah'] ?? 0}')),
                          DataCell(
                            Text(
                              'Rp ${controller.formatCurrency(double.tryParse(transaksi['total_harga']?.toString() ?? '0') ?? 0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                (transaksi['metode_pembayaran']?.toString() ??
                                        'CASH')
                                    .toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.blue[700],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              _formatTime(transaksi['created_at']?.toString()),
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

  // Export functions
  void _exportTransaksiToCSV() {
    // Gunakan fungsi export PDF dari controller
    controller.exportToPdf();
  }

  String _getRingkasanTitle() {
    switch (controller.selectedPeriode.value) {
      case PeriodeLaporan.harian:
        return 'Ringkasan Harian';
      case PeriodeLaporan.mingguan:
        return 'Ringkasan Mingguan';
      case PeriodeLaporan.bulanan:
        return 'Ringkasan Bulanan';
    }
  }

  String _formatTime(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }
}
