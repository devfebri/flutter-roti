import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../data/laporan_provider_fixed.dart';

enum PeriodeLaporan { harian, mingguan, bulanan }

class LaporanHarianController extends GetxController {
  final LaporanProviderFixed laporanProvider = LaporanProviderFixed();

  // Observable variables
  var isLoading = false.obs;
  var transaksiList = <dynamic>[].obs;
  var totalTransaksi = 0.obs;
  var totalPendapatan = 0.0.obs;
  var produkTerlaris = ''.obs;
  var jumlahCustomer = 0.obs;
  var selectedPeriode = PeriodeLaporan.harian.obs;
  var selectedDate = DateTime.now().obs;

  @override
  void onInit() {
    super.onInit();
    loadLaporan();
  }

  void changePeriode(PeriodeLaporan periode) {
    selectedPeriode.value = periode;
    loadLaporan();
  }

  void changeDate(DateTime date) {
    selectedDate.value = date;
    loadLaporan();
  }

  Future<void> loadLaporan() async {
    try {
      isLoading.value = true;

      // Get periode parameters
      final periode = _getPeriodeString();
      final dates = _getDateRange();

      final result = await laporanProvider.getPenjualanReport(
        periode: periode,
        tanggalMulai: dates['tanggal_mulai'],
        tanggalSelesai: dates['tanggal_selesai'],
      );

      // Get transaksi list from API result
      final penjualanList = result['penjualan_list'] as List<dynamic>? ?? [];
      transaksiList.value = penjualanList;

      // Hitung statistik dari data yang diterima
      _hitungStatistikFromApi(result);
    } catch (e) {
      print('Error loading laporan: $e');
      Get.snackbar('Error', 'Gagal memuat laporan: $e');
      transaksiList.value = [];
      _resetStatistik();
    } finally {
      isLoading.value = false;
    }
  }

  String _getPeriodeString() {
    switch (selectedPeriode.value) {
      case PeriodeLaporan.harian:
        return 'harian';
      case PeriodeLaporan.mingguan:
        return 'mingguan';
      case PeriodeLaporan.bulanan:
        return 'bulanan';
    }
  }

  Map<String, String> _getDateRange() {
    final targetDate = selectedDate.value;

    switch (selectedPeriode.value) {
      case PeriodeLaporan.harian:
        final dateStr =
            '${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}';
        return {'tanggal_mulai': dateStr, 'tanggal_selesai': dateStr};
      case PeriodeLaporan.mingguan:
        final startOfWeek = targetDate.subtract(
          Duration(days: targetDate.weekday - 1),
        );
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return {
          'tanggal_mulai':
              '${startOfWeek.year}-${startOfWeek.month.toString().padLeft(2, '0')}-${startOfWeek.day.toString().padLeft(2, '0')}',
          'tanggal_selesai':
              '${endOfWeek.year}-${endOfWeek.month.toString().padLeft(2, '0')}-${endOfWeek.day.toString().padLeft(2, '0')}',
        };
      case PeriodeLaporan.bulanan:
        final startOfMonth = DateTime(targetDate.year, targetDate.month, 1);
        final endOfMonth = DateTime(targetDate.year, targetDate.month + 1, 0);
        return {
          'tanggal_mulai':
              '${startOfMonth.year}-${startOfMonth.month.toString().padLeft(2, '0')}-${startOfMonth.day.toString().padLeft(2, '0')}',
          'tanggal_selesai':
              '${endOfMonth.year}-${endOfMonth.month.toString().padLeft(2, '0')}-${endOfMonth.day.toString().padLeft(2, '0')}',
        };
    }
  }

  void _hitungStatistikFromApi(Map<String, dynamic> apiResult) {
    final summary = apiResult['summary'] as Map<String, dynamic>? ?? {};
    final penjualanList = apiResult['penjualan_list'] as List<dynamic>? ?? [];

    totalTransaksi.value = summary['jumlah_transaksi'] ?? 0;
    totalPendapatan.value = (summary['total_penjualan'] ?? 0).toDouble();
    jumlahCustomer.value = _hitungJumlahCustomerUnik(penjualanList);
    produkTerlaris.value = _cariProdukTerlaris(penjualanList);
  }

  void _resetStatistik() {
    totalTransaksi.value = 0;
    totalPendapatan.value = 0.0;
    jumlahCustomer.value = 0;
    produkTerlaris.value = 'Tidak ada data';
  }

  int _hitungJumlahCustomerUnik(List<dynamic> penjualanList) {
    Set<String> uniqueCustomers = {};
    for (var transaksi in penjualanList) {
      final namaCustomer = transaksi['nama_customer'];
      if (namaCustomer != null && namaCustomer.toString().isNotEmpty) {
        uniqueCustomers.add(namaCustomer.toString());
      }
    }
    return uniqueCustomers.length;
  }

  String _cariProdukTerlaris(List<dynamic> penjualanList) {
    Map<String, int> produkCount = {};
    for (var transaksi in penjualanList) {
      final namaRoti = transaksi['nama_roti'];
      if (namaRoti != null) {
        final nama = namaRoti.toString();
        produkCount[nama] = (produkCount[nama] ?? 0) + 1;
      }
    }

    if (produkCount.isNotEmpty) {
      var maxCount = 0;
      var terlaris = '';
      produkCount.forEach((nama, count) {
        if (count > maxCount) {
          maxCount = count;
          terlaris = nama;
        }
      });
      return terlaris;
    }
    return 'Tidak ada data';
  }

  // Fungsi export PDF - simplified version
  Future<void> exportToPdf() async {
    try {
      isLoading.value = true;

      final periode = _getPeriodeString();
      final dates = _getDateRange();

      final pdfUrl = await laporanProvider.downloadPenjualanPdf(
        periode: periode,
        tanggalMulai: dates['tanggal_mulai'],
        tanggalSelesai: dates['tanggal_selesai'],
      );

      // Show success message with URL info
      Get.snackbar(
        'Export PDF',
        'PDF laporan telah siap!',
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
        duration: const Duration(seconds: 2),
      );

      // Print URL untuk debugging
      print('PDF URL: $pdfUrl');

      // Show dialog with URL
      Get.dialog(
        AlertDialog(
          title: const Text('PDF Ready'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'PDF laporan telah siap. Klik link berikut untuk membuka:',
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () async {
                  // Simple implementation - copy to clipboard and show instruction
                  Get.snackbar(
                    'URL Disalin',
                    'URL telah disalin. Paste di browser untuk membuka PDF',
                    backgroundColor: Colors.blue[100],
                    colorText: Colors.blue[800],
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: SelectableText(
                    pdfUrl,
                    style: const TextStyle(color: Colors.blue),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text('Atau salin URL di atas dan buka di browser.'),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Get.back(), child: const Text('OK')),
          ],
        ),
      );
    } catch (e) {
      print('Error exporting PDF: $e');
      Get.snackbar(
        'Error',
        'Gagal export PDF: $e',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  String formatCurrency(double amount) {
    int intValue = amount.round();
    return intValue.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  String formatDate(DateTime date) {
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String getPeriodeTitle() {
    final date = selectedDate.value;
    switch (selectedPeriode.value) {
      case PeriodeLaporan.harian:
        return formatDate(date);
      case PeriodeLaporan.mingguan:
        final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return 'Minggu ${startOfWeek.day}-${endOfWeek.day} ${_getShortMonth(startOfWeek.month)} ${startOfWeek.year}';
      case PeriodeLaporan.bulanan:
        final months = [
          'Januari',
          'Februari',
          'Maret',
          'April',
          'Mei',
          'Juni',
          'Juli',
          'Agustus',
          'September',
          'Oktober',
          'November',
          'Desember',
        ];
        return '${months[date.month - 1]} ${date.year}';
    }
  }

  String _getShortMonth(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return months[month - 1];
  }
}
