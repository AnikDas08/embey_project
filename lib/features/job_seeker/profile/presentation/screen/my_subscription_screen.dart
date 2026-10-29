import 'package:embeyi/features/job_seeker/profile/presentation/screen/subscription_pack_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../core/component/text/common_text.dart';
import '../../../../../core/utils/extensions/extension.dart';
import '../controller/my_subscription_controller.dart';
import '../controller/profile_controller.dart';

class MySubscriptionScreen extends StatelessWidget {
  const MySubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MySubscriptionController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),

            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (controller.errorMessage.value.isNotEmpty) {
                  final err = controller.errorMessage.value.toLowerCase();
                  final isNoSub = err.contains('exist') ||
                      err.contains('exitst') ||
                      err.contains('no subscription') ||
                      err.contains('not found') ||
                      err.contains('no active');

                  if (isNoSub) {
                    return RefreshIndicator(
                      onRefresh: controller.fetchMySubscription,
                      color: const Color(0xFF3B4DE3),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Column(
                            children: [
                              32.height,
                              _buildProfileSection(controller),
                              32.height,
                              _buildNoSubscriptionCard(),
                              40.height,
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64.sp,
                            color: Colors.red.shade300,
                          ),
                          16.height,
                          CommonText(
                            text: controller.errorMessage.value,
                            fontSize: 14,
                            color: Colors.red,
                            textAlign: TextAlign.center,
                          ),
                          24.height,
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: controller.fetchMySubscription,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF3B4DE3),
                                    side: const BorderSide(color: Color(0xFF3B4DE3)),
                                    padding: EdgeInsets.symmetric(vertical: 12.h),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                  ),
                                  child: const CommonText(
                                    text: 'Retry',
                                    fontSize: 14,
                                    color: Color(0xFF3B4DE3),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    await Get.to(() => const SubscriptionPackScreen());
                                    controller.fetchMySubscription();
                                    if (Get.isRegistered<ProfileController>()) {
                                      Get.find<ProfileController>().getProfileRepo();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF3B4DE3),
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(vertical: 12.h),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                  ),
                                  child: const CommonText(
                                    text: 'Buy Plan',
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.fetchMySubscription,
                  color: const Color(0xFF3B4DE3),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        children: [
                          32.height,

                          // Profile Section
                          _buildProfileSection(controller),

                          if (controller.hasSubscription.value) ...[
                            40.height,

                            // Subscription Details Table
                            _buildSubscriptionTable(controller),

                            40.height,

                            // Renew Button
                            _buildRenewButton(controller),

                            40.height,
                          ] else ...[
                            32.height,

                            // No Subscription Card
                            _buildNoSubscriptionCard(),

                            40.height,
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Icon(
              Icons.arrow_back_ios,
              size: 20.sp,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Center(
              child: CommonText(
                text: 'My Subscription',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          SizedBox(width: 20.w),
        ],
      ),
    );
  }

  Widget _buildProfileSection(MySubscriptionController controller) {
    return Obx(() {
      final hasSub = controller.hasSubscription.value;
      return Column(
        children: [
          // Profile Image
          Container(
            width: 100.w,
            height: 100.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF1E3A5F),
              border: Border.all(color: Colors.grey.shade200, width: 2),
            ),
            child: ClipOval(
              child: controller.userImage.value.isNotEmpty
                  ? Image.network(
                      controller.fullImageUrl,
                      width: 100.w,
                      height: 100.w,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.person,
                          size: 50.sp,
                          color: Colors.white,
                        );
                      },
                    )
                  : Icon(
                      Icons.person,
                      size: 50.sp,
                      color: Colors.white,
                    ),
            ),
          ),

          16.height,

          // Name
          CommonText(
            text: controller.userName.value.isNotEmpty
                ? controller.userName.value
                : 'User Profile',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),

          if (controller.userDesignation.value.isNotEmpty) ...[
            6.height,
            CommonText(
              text: controller.userDesignation.value,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade600,
            ),
          ],

          12.height,

          // Plan Badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: hasSub
                  ? (controller.isActive
                      ? const Color(0xFFFFF4E6)
                      : Colors.grey.shade200)
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20.r),
              border: !hasSub ? Border.all(color: Colors.grey.shade300) : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  hasSub
                      ? Icons.workspace_premium
                      : Icons.card_membership_outlined,
                  color: hasSub
                      ? (controller.isActive
                          ? const Color(0xFFFF9800)
                          : Colors.grey.shade600)
                      : Colors.grey.shade600,
                  size: 18.sp,
                ),
                6.width,
                CommonText(
                  text: hasSub
                      ? controller.packageName.value
                      : 'No Active Subscription',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: hasSub
                      ? (controller.isActive
                          ? const Color(0xFFFF9800)
                          : Colors.grey.shade600)
                      : Colors.grey.shade700,
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildNoSubscriptionCard([MySubscriptionController? subCtrl]) {
    final controller = subCtrl ?? Get.find<MySubscriptionController>();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B4DE3).withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 72.w,
            height: 72.w,
            decoration: BoxDecoration(
              color: const Color(0xFF3B4DE3).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.workspace_premium_outlined,
              size: 40.sp,
              color: const Color(0xFF3B4DE3),
            ),
          ),
          18.height,
          const CommonText(
            text: 'You have no subscription',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
            textAlign: TextAlign.center,
          ),
          10.height,
          CommonText(
            text:
                'You currently do not have an active subscription package. Subscribe to a plan to unlock auto-apply, unlimited job applications, and priority visibility to recruiters.',
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: Colors.grey.shade600,
            textAlign: TextAlign.center,
            maxLines: 4,
          ),
          24.height,
          SizedBox(
            width: double.infinity,
            height: 50.h,
            child: ElevatedButton(
              onPressed: () async {
                await Get.to(() => const SubscriptionPackScreen());
                controller.fetchMySubscription();
                if (Get.isRegistered<ProfileController>()) {
                  Get.find<ProfileController>().getProfileRepo();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B4DE3),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                shadowColor: const Color(0xFF3B4DE3).withOpacity(0.3),
              ),
              child: const CommonText(
                text: 'Buy Subscription',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionTable(MySubscriptionController controller) {
    return Obx(() {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey.shade200, width: 1),
        ),
        child: Column(
          children: [
            _buildTableRow('Pack Name', controller.packageName.value,
                isFirst: true),
            _buildDivider(),
            _buildTableRow('Price', controller.formattedPrice),
            _buildDivider(),
            _buildTableRow('Start Date', controller.startDate.value),
            _buildDivider(),
            _buildTableRow('End Date', controller.endDate.value),
            _buildDivider(),
            _buildTableRow(
              'Remaining Days',
              controller.remainingDaysText,
              isLast: true,
              valueColor: controller.remainingDays.value < 5
                  ? Colors.red
                  : Colors.black87,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTableRow(
      String label,
      String value, {
        bool isFirst = false,
        bool isLast = false,
        Color? valueColor,
      }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CommonText(
            text: label,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
          CommonText(
            text: value,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.black87,
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      color: Colors.grey.shade200,
    );
  }

  Widget _buildRenewButton(MySubscriptionController controller) {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: () async {
          await Get.to(() => const SubscriptionPackScreen());
          controller.fetchMySubscription();
          if (Get.isRegistered<ProfileController>()) {
            Get.find<ProfileController>().getProfileRepo();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3B4DE3),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          shadowColor: const Color(0xFF3B4DE3).withOpacity(0.3),
        ),
        child: const CommonText(
          text: 'Renew Pack',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}