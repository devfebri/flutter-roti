import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../data/laporan_provider_fixed.dart';
import 'package:sp_util/sp_util.dart';

class LaporanController extends GetxController {
  final LaporanProviderFixed provider = LaporanProviderFixed();

  // Observable variables
  var isLoading = false.obs;
  var selectedLaporanType = 'waste'.obs;

  // Date range
  var tanggalMulai = Rxn<DateTime>();
  var tanggalSelesai = Rxn<DateTime>();

  // Data laporan
  var wasteReportData = <String, dynamic>{}.obs;
  var poReportData = <String, dynamic>{}.obs;
  var penjualanReportData = <String, dynamic>{}.obs;
  var penjualanTertinggiReportData = <String, dynamic>{}.obs;
  var penjualanTerendahReportData = <String, dynamic>{}.obs;
  var dashboardStats = <String, dynamic>{}.obs;

  // Dynamic laporan type options based on role
  List<String> get laporanTypeOptions {
    final role = SpUtil.getString('role')?.toLowerCase() ?? '';

    switch (role) {
      case 'frontliner':
        return ['penjualan', 'penjualan_tertinggi', 'penjualan_terendah'];
      case 'kepalatokokios':
        return ['waste', 'purchase_order','penjualan', 'penjualan_tertinggi', 'penjualan_terendah'];
      case 'admin':
      case 'pimpinan':
        return ['waste', 'purchase_order', 'penjualan'];
      case 'kepalabakery':
        return ['purchase_order'];
      default:
        return ['penjualan'];
    }
  }

  // Get display text for laporan type
  String getLaporanTypeDisplayText(String type) {
    switch (type) {
      case 'waste':
        return 'Waste';
      case 'purchase_order':
        return 'Purchase Order';
      case 'penjualan':
        return 'Penjualan';
      case 'penjualan_tertinggi':
        return 'Penjualan Tertinggi';
      case 'penjualan_terendah':
        return 'Penjualan Terendah';
      default:
        return type;
    }
  }

  @override
  void onInit() {
    super.onInit();
    // Set default laporan type based on role
    if (laporanTypeOptions.isNotEmpty) {
      selectedLaporanType.value = laporanTypeOptions.first;
    }
    // Set default dates (last 30 days)
    tanggalSelesai.value = DateTime.now();
    tanggalMulai.value = DateTime.now().subtract(const Duration(days: 30));
    loadDashboardStats();
  }

  void changeLaporanType(String type) {
    selectedLaporanType.value = type;
    // Clear previous data
    wasteReportData.clear();
    poReportData.clear();
    penjualanReportData.clear();
    penjualanTertinggiReportData.clear();
    penjualanTerendahReportData.clear();
  }

  void setTanggalMulai(DateTime? date) {
    tanggalMulai.value = date;
  }

  void setTanggalSelesai(DateTime? date) {
    tanggalSelesai.value = date;
  }

  Future<void> loadDashboardStats() async {
    try {
      isLoading.value = true;
      final stats = await provider.getDashboardStats();
      dashboardStats.value = stats;
    } catch (e) {
      // Get.snackbar('Error', 'Gagal memuat statistik dashboard: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadReport() async {
    switch (selectedLaporanType.value) {
      case 'waste':
        await loadWasteReport();
        break;
      case 'purchase_order':
        await loadPurchaseOrderReport();
        break;
      case 'penjualan':
        await loadPenjualanReport();
        break;
      case 'penjualan_tertinggi':
        await loadPenjualanTertinggiReport();
        break;
      case 'penjualan_terendah':
        await loadPenjualanTerendahReport();
        break;
      default:
        Get.snackbar('Error', 'Jenis laporan tidak dikenali');
    }
  }

  Future<void> loadWasteReport() async {
    try {
      isLoading.value = true;

      if (tanggalMulai.value == null || tanggalSelesai.value == null) {
        Get.snackbar('Error', 'Silakan pilih tanggal mulai dan selesai');
        return;
      }

      String tanggalMulaiStr =
          tanggalMulai.value!.toIso8601String().split('T')[0];
      String tanggalSelesaiStr =
          tanggalSelesai.value!.toIso8601String().split('T')[0];

      final data = await provider.getWasteReport(
        periode: 'custom',
        tanggalMulai: tanggalMulaiStr,
        tanggalSelesai: tanggalSelesaiStr,
      );
      print('=== DEBUGGING MULTIPLE PRODUCTS DATA ===');
      print('Data being sent to API: $data');

      wasteReportData.value = data;
      Get.snackbar('Sukses', 'Laporan waste berhasil dimuat');
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat laporan waste: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPurchaseOrderReport() async {
    try {
      isLoading.value = true;

      if (tanggalMulai.value == null || tanggalSelesai.value == null) {
        Get.snackbar('Error', 'Silakan pilih tanggal mulai dan selesai');
        return;
      }

      String tanggalMulaiStr =
          tanggalMulai.value!.toIso8601String().split('T')[0];
      String tanggalSelesaiStr =
          tanggalSelesai.value!.toIso8601String().split('T')[0];

      final data = await provider.getPurchaseOrderReport(
        periode: 'custom',
        tanggalMulai: tanggalMulaiStr,
        tanggalSelesai: tanggalSelesaiStr,
      );

      poReportData.value = data;
      Get.snackbar('Sukses', 'Laporan Purchase Order berhasil dimuat');
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat laporan PO: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPenjualanReport() async {
    try {
      isLoading.value = true;

      if (tanggalMulai.value == null || tanggalSelesai.value == null) {
        Get.snackbar('Error', 'Silakan pilih tanggal mulai dan selesai');
        return;
      }

      String tanggalMulaiStr =
          tanggalMulai.value!.toIso8601String().split('T')[0];
      String tanggalSelesaiStr =
          tanggalSelesai.value!.toIso8601String().split('T')[0];

      final data = await provider.getPenjualanReport(
        periode: 'custom',
        tanggalMulai: tanggalMulaiStr,
        tanggalSelesai: tanggalSelesaiStr,
      );

      penjualanReportData.value = data;
      Get.snackbar('Sukses', 'Laporan penjualan berhasil dimuat');
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat laporan penjualan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPenjualanTertinggiReport() async {
    try {
      isLoading.value = true;

      if (tanggalMulai.value == null || tanggalSelesai.value == null) {
        Get.snackbar('Error', 'Silakan pilih tanggal mulai dan selesai');
        return;
      }

      String tanggalMulaiStr =
          tanggalMulai.value!.toIso8601String().split('T')[0];
      String tanggalSelesaiStr =
          tanggalSelesai.value!.toIso8601String().split('T')[0];

      final data = await provider.getPenjualanTertinggiReport(
        periode: 'custom',
        tanggalMulai: tanggalMulaiStr,
        tanggalSelesai: tanggalSelesaiStr,
      );

      penjualanTertinggiReportData.value = data;
      Get.snackbar('Sukses', 'Laporan penjualan tertinggi berhasil dimuat');
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat laporan penjualan tertinggi: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPenjualanTerendahReport() async {
    try {
      isLoading.value = true;

      if (tanggalMulai.value == null || tanggalSelesai.value == null) {
        Get.snackbar('Error', 'Silakan pilih tanggal mulai dan selesai');
        return;
      }

      String tanggalMulaiStr =
          tanggalMulai.value!.toIso8601String().split('T')[0];
      String tanggalSelesaiStr =
          tanggalSelesai.value!.toIso8601String().split('T')[0];

      final data = await provider.getPenjualanTerendahReport(
        periode: 'custom',
        tanggalMulai: tanggalMulaiStr,
        tanggalSelesai: tanggalSelesaiStr,
      );

      penjualanTerendahReportData.value = data;
      Get.snackbar('Sukses', 'Laporan penjualan terendah berhasil dimuat');
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat laporan penjualan terendah: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> debugPurchaseOrder() async {
    try {
      final data = await provider.debugPurchaseOrder();
      print('Debug data received: $data');
      Get.snackbar('Debug', 'Check console for debug info');
    } catch (e) {
      print('Debug error: $e');
      Get.snackbar('Debug Error', e.toString());
    }
  }

  String get periodeDisplayText {
    if (tanggalMulai.value != null && tanggalSelesai.value != null) {
      String startDate =
          tanggalMulai.value!.day.toString().padLeft(2, '0') +
          '/' +
          tanggalMulai.value!.month.toString().padLeft(2, '0') +
          '/' +
          tanggalMulai.value!.year.toString();
      String endDate =
          tanggalSelesai.value!.day.toString().padLeft(2, '0') +
          '/' +
          tanggalSelesai.value!.month.toString().padLeft(2, '0') +
          '/' +
          tanggalSelesai.value!.year.toString();
      return '$startDate - $endDate';
    }
    return 'Pilih tanggal';
  }

  String get laporanTypeDisplayText {
    switch (selectedLaporanType.value) {
      case 'waste':
        return 'Laporan Waste';
      case 'purchase_order':
        return 'Laporan Purchase Order';
      case 'penjualan':
        return 'Laporan Penjualan';
      case 'penjualan_tertinggi':
        return 'Laporan Penjualan Tertinggi';
      case 'penjualan_terendah':
        return 'Laporan Penjualan Terendah';
      default:
        return 'Laporan';
    }
  }

  String formatCurrency(dynamic value) {
    if (value == null) return 'Rp 0';
    final number = double.tryParse(value.toString()) ?? 0.0;
    return 'Rp ${number.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  String formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  // Alias for purchase order data (for LaporanBakeryView compatibility)
  Map<String, dynamic> get purchaseOrderData => poReportData;

  // Refresh report method
  Future<void> refreshReport() async {
    await loadPurchaseOrderReport();
  }

  // Export PDF functions
  Future<void> exportWastePdf() async {
    try {
      isLoading.value = true;

      if (tanggalMulai.value == null || tanggalSelesai.value == null) {
        Get.snackbar('Error', 'Silakan pilih tanggal mulai dan selesai');
        return;
      }

      String tanggalMulaiStr =
          tanggalMulai.value!.toIso8601String().split('T')[0];
      String tanggalSelesaiStr =
          tanggalSelesai.value!.toIso8601String().split('T')[0];

      final pdfUrl = await provider.downloadWastePdf(
        periode: 'custom',
        tanggalMulai: tanggalMulaiStr,
        tanggalSelesai: tanggalSelesaiStr,
      );

      _showPdfDialog('Waste', pdfUrl);
    } catch (e) {
      print('Error exporting Waste PDF: $e');
      Get.snackbar(
        'Error',
        'Gagal export PDF Waste: $e',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> exportPurchaseOrderPdf() async {
    try {
      isLoading.value = true;

      if (tanggalMulai.value == null || tanggalSelesai.value == null) {
        Get.snackbar('Error', 'Silakan pilih tanggal mulai dan selesai');
        return;
      }

      String tanggalMulaiStr =
          tanggalMulai.value!.toIso8601String().split('T')[0];
      String tanggalSelesaiStr =
          tanggalSelesai.value!.toIso8601String().split('T')[0];

      final pdfUrl = await provider.downloadPurchaseOrderPdf(
        periode: 'custom',
        tanggalMulai: tanggalMulaiStr,
        tanggalSelesai: tanggalSelesaiStr,
      );

      _showPdfDialog('Purchase Order', pdfUrl);
    } catch (e) {
      print('Error exporting Purchase Order PDF: $e');
      Get.snackbar(
        'Error',
        'Gagal export PDF Purchase Order: $e',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> exportPenjualanPdf() async {
    try {
      isLoading.value = true;

      if (tanggalMulai.value == null || tanggalSelesai.value == null) {
        Get.snackbar('Error', 'Silakan pilih tanggal mulai dan selesai');
        return;
      }

      String tanggalMulaiStr =
          tanggalMulai.value!.toIso8601String().split('T')[0];
      String tanggalSelesaiStr =
          tanggalSelesai.value!.toIso8601String().split('T')[0];

      final pdfUrl = await provider.downloadPenjualanPdf(
        periode: 'custom',
        tanggalMulai: tanggalMulaiStr,
        tanggalSelesai: tanggalSelesaiStr,
      );

      _showPdfDialog('Penjualan', pdfUrl);
    } catch (e) {
      print('Error exporting Penjualan PDF: $e');
      Get.snackbar(
        'Error',
        'Gagal export PDF Penjualan: $e',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> exportPenjualanTertinggiPdf() async {
    try {
      isLoading.value = true;

      if (tanggalMulai.value == null || tanggalSelesai.value == null) {
        Get.snackbar('Error', 'Silakan pilih tanggal mulai dan selesai');
        return;
      }

      String tanggalMulaiStr =
          tanggalMulai.value!.toIso8601String().split('T')[0];
      String tanggalSelesaiStr =
          tanggalSelesai.value!.toIso8601String().split('T')[0];

      final pdfUrl = await provider.downloadPenjualanTertinggiPdf(
        periode: 'custom',
        tanggalMulai: tanggalMulaiStr,
        tanggalSelesai: tanggalSelesaiStr,
      );

      _showPdfDialog('Penjualan Tertinggi', pdfUrl);
    } catch (e) {
      print('Error exporting Penjualan Tertinggi PDF: $e');
      Get.snackbar(
        'Error',
        'Gagal export PDF Penjualan Tertinggi: $e',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> exportPenjualanTerendahPdf() async {
    try {
      isLoading.value = true;

      if (tanggalMulai.value == null || tanggalSelesai.value == null) {
        Get.snackbar('Error', 'Silakan pilih tanggal mulai dan selesai');
        return;
      }

      String tanggalMulaiStr =
          tanggalMulai.value!.toIso8601String().split('T')[0];
      String tanggalSelesaiStr =
          tanggalSelesai.value!.toIso8601String().split('T')[0];

      final pdfUrl = await provider.downloadPenjualanTerendahPdf(
        periode: 'custom',
        tanggalMulai: tanggalMulaiStr,
        tanggalSelesai: tanggalSelesaiStr,
      );

      _showPdfDialog('Penjualan Terendah', pdfUrl);
    } catch (e) {
      print('Error exporting Penjualan Terendah PDF: $e');
      Get.snackbar(
        'Error',
        'Gagal export PDF Penjualan Terendah: $e',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _showPdfDialog(String reportType, String pdfUrl) async {
    Get.snackbar(
      'Export PDF',
      'PDF $reportType telah siap!',
      backgroundColor: Colors.green[100],
      colorText: Colors.green[800],
      duration: const Duration(seconds: 2),
    );

    // Show dialog with clickable URL
    Get.dialog(
      AlertDialog(
        title: Text('PDF $reportType Ready'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('PDF laporan $reportType telah siap. Klik link berikut:'),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {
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
  }
}
