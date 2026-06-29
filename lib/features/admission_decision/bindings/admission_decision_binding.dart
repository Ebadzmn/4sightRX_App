import 'package:get/get.dart';
import '../controllers/admission_decision_controller.dart';

class AdmissionDecisionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdmissionDecisionController>(
      () => AdmissionDecisionController(),
    );
  }
}
