import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import '../controllers/complaints_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController(), fenix: true);

    Get.lazyPut<ComplaintsController>(
      () => ComplaintsController(),
      fenix: true,
    );
  }
}
