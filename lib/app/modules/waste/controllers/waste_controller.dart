import 'package:app_putri/app/data/waste_provider.dart';
import 'package:get/get.dart';

class WasteController extends GetxController {
  var wasteList = [].obs;
  var availableStokList = [].obs;
  var selectedProducts = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var name = ''.obs;
  var role = ''.obs;
  var nextKodeWaste = ''.obs;

  final WasteProvider provider = WasteProvider();

  @override
  void onInit() {
    super.onInit();
    fetchWaste();
    fetchAvailableStok();
    fetchNextKodeWaste();
  }

  void fetchWaste() async {
    isLoading.value = true;
    wasteList.value = await provider.getWasteList();
    isLoading.value = false;
  }

  void fetchAvailableStok() async {
    isLoading.value = true;
    final stokList = await provider.getAvailableStok();
    availableStokList.value = stokList;
    print('Available stok: $stokList');
    isLoading.value = false;
  }

  void fetchNextKodeWaste() async {
    try {
      print('Fetching next kode waste...');
      final kode = await provider.getNextKodeWaste();
      print('Received kode waste: $kode');
      nextKodeWaste.value = kode;
      print('nextKodeWaste.value updated to: ${nextKodeWaste.value}');
    } catch (e) {
      print('Error fetching next kode waste: $e');
      nextKodeWaste.value = 'Error loading kode';
    }
  }

  void addProductToSelection(Map<String, dynamic> stok) {
    // Check if already added
    bool exists = selectedProducts.any(
      (product) => product['stok_history_id'] == stok['id'],
    );

    if (!exists) {
      selectedProducts.add({
        'stok_history_id': stok['id'],
        'nama_roti': stok['nama_roti'],
        'rasa_roti': stok['rasa_roti'],
        'stok_tersedia': stok['stok'],
        'jumlah_waste': 1,
        'tampil': stok['tampil'],
      });
    }
  }

  void removeProductFromSelection(int stokHistoryId) {
    selectedProducts.removeWhere(
      (product) => product['stok_history_id'] == stokHistoryId,
    );
  }

  void updateProductQuantity(int stokHistoryId, int quantity) {
    final index = selectedProducts.indexWhere(
      (product) => product['stok_history_id'] == stokHistoryId,
    );
    if (index != -1) {
      selectedProducts[index]['jumlah_waste'] = quantity;
    }
  }

  void clearSelection() {
    selectedProducts.clear();
  }

  Future<void> addWaste(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      print('Adding waste with data: $data');
      final success = await provider.addWaste(data);
      if (success) {
        Get.snackbar('Sukses', 'Data waste berhasil ditambahkan');
        clearSelection();
        fetchWaste();
        fetchAvailableStok(); // Refresh available stock
        fetchNextKodeWaste(); // Refresh next kode waste
      } else {
        Get.snackbar('Error', 'Gagal menambah data waste');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateWaste(int id, Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      final success = await provider.updateWaste(id, data);
      if (success) {
        Get.snackbar('Sukses', 'Data waste berhasil diupdate');
        fetchWaste();
        fetchAvailableStok(); // Refresh available stock
      } else {
        Get.snackbar('Error', 'Gagal update data waste');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteWaste(int id) async {
    final success = await provider.deleteWaste(id);
    if (success) {
      Get.snackbar('Sukses', 'Data waste berhasil dihapus');
      fetchWaste();
      fetchAvailableStok(); // Refresh available stock
    } else {
      Get.snackbar('Error', 'Gagal menghapus data waste');
    }
  }
}
