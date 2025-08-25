import 'package:get/get.dart';

import '../controllers/rotipodetail_controller.dart';

class RotipodetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RotipodetailController>(
      () => RotipodetailController(),
    );
  }
}
