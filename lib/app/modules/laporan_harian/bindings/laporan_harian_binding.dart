import 'package:get/get.dart';
import '../controllers/laporan_harian_controller.dart';

class LaporanHarianBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LaporanHarianController>(() => LaporanHarianController());
  }
}
