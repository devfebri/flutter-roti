import 'package:get/get.dart';
import '../../../data/rotipo_provider.dart';

class RotipoController extends GetxController {
  final RotipoProvider provider = RotipoProvider();

  var isLoading = false.obs;
  var rotiPoList = <dynamic>[].obs;
  var groupedRotiPoList = <Map<String, dynamic>>[].obs;
  var rotiRawList = <dynamic>[].obs;
  var selectedProducts = <Map<String, dynamic>>[].obs;
  var nextKodePo = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchRotiPo();
    fetchRawRoti();
    fetchNextKodePo();
  }

  void fetchRotiPo() async {
    isLoading.value = true;
    try {
      final data = await provider.getRotiPoList();
      rotiPoList.value = data;
      groupedRotiPoList.value = _groupRotiPoList(data);
    } finally {
      isLoading.value = false;
    }
  }

  void fetchRawRoti() async {
    final data = await provider.getRawRoti();
    rotiRawList.value = data;
  }

  void fetchNextKodePo() async {
    nextKodePo.value = await provider.getNextKodePo();
  }

  List<Map<String, dynamic>> _groupRotiPoList(List<dynamic> data) {
    // Grouping logic here, adjust as needed for your backend response
    // For now, just return as is
    print('DEBUG rotiPoList: $data');
    return List<Map<String, dynamic>>.from(data);
  }

  void addProductToSelection(Map<String, dynamic> product, int quantity) {
    final idx = selectedProducts.indexWhere(
      (p) => p['product']['id'] == product['id'],
    );
    if (idx >= 0) {
      selectedProducts[idx]['quantity'] = quantity;
    } else {
      selectedProducts.add({'product': product, 'quantity': quantity});
    }
  }

  void removeProductFromSelection(int productId) {
    selectedProducts.removeWhere((p) => p['product']['id'] == productId);
  }

  void clearSelectedProducts() {
    selectedProducts.clear();
  }

  int getTotalItems() {
    int total = 0;
    for (final item in selectedProducts) {
      total += item['quantity'] as int;
    }
    return total;
  }

  Future<void> addRotiPo(Map<String, dynamic> data) async {
    // Compose data for provider
    data['roti_ids'] =
        selectedProducts.map((e) => e['product']['id'] as int).toList();
    data['jumlah_pos'] =
        selectedProducts.map((e) => e['quantity'] as int).toList();
    await provider.addRotiPo(data);
    fetchRotiPo();
    clearSelectedProducts();
    fetchNextKodePo();
  }

  Future<void> updateRotiPo(String id, Map<String, dynamic> data) async {
    // Compose data for provider
    data['roti_ids'] =
        selectedProducts.map((e) => e['product']['id'] as int).toList();
    data['jumlah_pos'] =
        selectedProducts.map((e) => e['quantity'] as int).toList();
    await provider.updateRotiPo(id, data);
    fetchRotiPo();
    clearSelectedProducts();
    fetchNextKodePo();
  }

  Future<void> deleteRotiPo(String id) async {
    await provider.deleteRotiPo(id);
    fetchRotiPo();
  }

  Future<void> accRotiPo(String id) async {
    await provider.accRotiPo(id);
    fetchRotiPo();
  }

  Future<void> prosesPo(String id) async {
    await provider.prosesPo(id);
    fetchRotiPo();
  }

  Future<void> tolakPo(String id) async {
    await provider.tolakPo(id);
    fetchRotiPo();
  }

  Future<void> kirimPo(String id) async {
    await provider.kirimPo(id);
    fetchRotiPo();
  }

  Future<void> selesaiRotiPo(String id) async {
    await provider.selesaiRotiPo(id);
    fetchRotiPo();
  }
}
