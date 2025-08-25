import 'package:app_putri/app/routes/app_pages.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:sp_util/sp_util.dart';

class DashboardController extends GetxController {
  var totalPegawai = "0".obs;
  var listData = [].obs;
  var name = ''.obs;
  var role = ''.obs;
  var token = ''.obs;

  @override
  void onInit() {
    // TODO: implement onInit
    // getDataPegawai();
    // print('DashboardController init');
    print('Token: ${SpUtil.getString('token')}');
    print('Name: ${SpUtil.getString('name')}');
    print('Role: ${SpUtil.getString('role')}');

    token.value = SpUtil.getString('token') ?? '';
    name.value = SpUtil.getString('name') ?? 'User';
    role.value = SpUtil.getString('role') ?? '';
    super.onInit();
  }

  void logout(BuildContext context) {
    SpUtil.clear();
    Get.offAllNamed(Routes.HOME);
  }

  void roti(BuildContext context) {
    Get.offAllNamed(Routes.ROTI);
  }

  void rotipo(BuildContext context) {
    Get.offAllNamed(Routes.ROTIPO);
  }

  void laporan(BuildContext context) {
    Get.toNamed(Routes.LAPORAN);
  }

  void laporanKios(BuildContext context) {
    Get.toNamed(Routes.LAPORAN);
  }

  void laporanBakery(BuildContext context) {
    Get.toNamed('/laporan-bakery');
  }

  void user(BuildContext context) {
    Get.offAllNamed(Routes.USER);
  }

  void waste(BuildContext context) {
    Get.offAllNamed(Routes.WASTE);
  }

  void transaksi(BuildContext context) {
    Get.offAllNamed(Routes.TRANSAKSI);
  }

  void stok(BuildContext context) {
    Get.offAllNamed(Routes.STOK);
  }

  // void getDataPegawai() {
  //   listData.clear();
  //   PegawaiProvider().dpegawai().then((value) {
  //     var responseBody = value.body;
  //     for (var element in responseBody) {
  //       var pegawai = {'id': element['id'], 'name': element['name']};
  //       listData.add(pegawai);
  //     }
  //     // print(responseBody);
  //   });
  // }
}
