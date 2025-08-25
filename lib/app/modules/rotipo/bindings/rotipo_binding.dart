import 'package:get/get.dart';

import '../controllers/rotipo_controller.dart';

class RotipoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RotipoController>(
      () => RotipoController(),
    );
  }
}
