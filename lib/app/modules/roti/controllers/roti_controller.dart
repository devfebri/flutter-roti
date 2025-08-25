import 'dart:io';
import 'package:get/get.dart';
import 'package:sp_util/sp_util.dart';
import '../../../data/roti_provider.dart';

class RotiController extends GetxController {
  var rotiList = [].obs;
  var isLoading = false.obs;
  var name = ''.obs;
  var role = ''.obs;
  var token = ''.obs;

  final RotiProvider provider = RotiProvider();

  @override
  void onInit() {
    print('Token: ${SpUtil.getString('token')}');
    print('Name: ${SpUtil.getString('name')}');
    print('Role: ${SpUtil.getString('role')}');
    name.value = SpUtil.getString('name') ?? 'User';
    role.value = SpUtil.getString('role') ?? '';
    super.onInit();
    fetchRoti();
  }

  void fetchRoti() async {
    isLoading.value = true;
    rotiList.value = await provider.getRotiList();
    print('rotiList: ${rotiList.length}');
    isLoading.value = false;
  }

  Future<void> addRoti(Map<String, dynamic> data, {File? imageFile}) async {
    print('Adding roti with data: $data');
    await provider.addRoti(data, imageFile: imageFile);
    fetchRoti();
  }

  Future<void> updateRoti(
    int id,
    Map<String, dynamic> data, {
    File? imageFile,
  }) async {
    await provider.updateRoti(id, data, imageFile: imageFile);
    fetchRoti();
  }

  Future<void> deleteRoti(int id) async {
    await provider.deleteRoti(id);
    fetchRoti();
  }

  Future<bool> checkApi() async {
    return await provider.checkApiAvailable();
  }
}
