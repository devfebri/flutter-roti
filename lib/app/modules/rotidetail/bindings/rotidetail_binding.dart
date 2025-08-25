import 'package:get/get.dart';

import '../controllers/rotidetail_controller.dart';

class RotidetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RotidetailController>(
      () => RotidetailController(),
    );
  }
}
