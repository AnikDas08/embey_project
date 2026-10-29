import 'package:embeyi/core/component/pop_up/success_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/services/api/api_service.dart';
import '../../../../../core/services/storage/storage_services.dart';
import '../../../../../core/utils/app_utils.dart';
import '../../../../job_seeker/profile/data/subscription_model.dart';
import '../../../home/presentation/controller/home_controller.dart';
import 'my_subscription_controllers.dart';
import 'profile_controller.dart';

class RecruiterSubscriptionController extends GetxController {
  final isLoading = true.obs;
  final isBuying = false.obs;
  final selectedPlanIndex = 0.obs;
  final packages = <PackageModel>[].obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPackages();
  }

  Future<void> fetchPackages() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await ApiService.get('package?type=employee');

      if (response.statusCode == 200) {
        packages.value = (response.data['data'] as List)
            .map((json) => PackageModel.fromJson(json))
            .toList();
      } else {
        errorMessage.value = response.data['message'] ?? 'Failed to fetch packages';
      }
    } catch (e) {
      errorMessage.value = 'Error fetching packages: $e';
      print('Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void selectPlan(int index) {
    selectedPlanIndex.value = index;
  }

  PackageModel? get selectedPackage {
    if (packages.isEmpty || selectedPlanIndex.value >= packages.length) {
      return null;
    }
    return packages[selectedPlanIndex.value];
  }

  void onBuyNow(PackageModel package) async {
    if (isBuying.value) return;

    try {
      isBuying.value = true;

      // Show processing dialog
      Get.dialog(
        const Center(
          child: CircularProgressIndicator(),
        ),
        barrierDismissible: false,
      );

      final response = await ApiService.post(
        "subscription/demo",
        body: {
          "receipt": package.id,
          "userId": LocalStorage.userId,
        },
      );

      // Dismiss processing dialog
      if (Get.isDialogOpen == true) {
        Get.back();
      }

      if (response.statusCode == 200) {
        // 1. Real-time instant update for RecruiterProfileController
        if (Get.isRegistered<RecruiterProfileController>()) {
          final profileCtrl = Get.find<RecruiterProfileController>();
          profileCtrl.subscription.value = package.name;
          profileCtrl.update();
          profileCtrl.getProfile();
        }

        // 2. Real-time instant update for RecruiterMySubscriptionController
        if (Get.isRegistered<RecruiterMySubscriptionController>()) {
          final mySubCtrl = Get.find<RecruiterMySubscriptionController>();
          mySubCtrl.hasSubscription.value = true;
          mySubCtrl.packageName.value = package.name;
          mySubCtrl.errorMessage.value = '';
          mySubCtrl.fetchMySubscription();
        }

        // 3. Update RecruiterHomeController
        if (Get.isRegistered<RecruiterHomeController>()) {
          Get.find<RecruiterHomeController>().getProfile();
        }

        // 4. Show success dialog
        SuccessDialog.show(
          message: "Payment Verification Successful! Your subscription to ${package.name} has been activated.",
          buttonText: "Confirm",
          onTap: () {
            Get.back(); // Close dialog
            Get.back(); // Return to previous screen (Profile or My Subscription)
          },
        );
      } else {
        final errorMsg = response.data['message'] ?? response.message;
        Utils.errorSnackBar("Payment Error", errorMsg.toString());
      }
    } catch (e) {
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      print("Error buying recruiter subscription: $e");
      Utils.errorSnackBar("Error", e.toString());
    } finally {
      isBuying.value = false;
    }
  }
}