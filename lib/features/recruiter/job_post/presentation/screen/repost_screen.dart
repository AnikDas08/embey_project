import 'package:embeyi/core/config/api/api_end_point.dart';
import 'package:embeyi/features/recruiter/job_post/presentation/controller/repost_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:embeyi/core/component/appbar/common_appbar.dart';
import 'package:embeyi/core/component/button/common_button.dart';
import 'package:embeyi/core/component/text/common_text.dart';
import 'package:embeyi/core/component/text_field/common_text_field.dart';
import 'package:embeyi/core/utils/constants/app_colors.dart';

class RepostScreen extends StatelessWidget {
  const RepostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(RepostController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: 'Re-Post', centerTitle: true),
      body: Obx(() {
        if (controller.isLoading.value && controller.jobDetails.value == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- IMAGE PICKER SECTION ---
                    _buildImagePicker(controller),

                    SizedBox(height: 24.h),

                    _buildLabel('Job Title'),
                    CommonTextField(
                        controller: controller.jobTitleController,
                        hintText: 'Enter title'
                    ),

                    SizedBox(height: 16.h),
                    Obx(() => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Job Category'),
                        _buildDropdown(
                          // Ensure the value actually exists in the current list of categories
                          value: controller.categories.any((e) => e['name'] == controller.selectedCategoryName.value)
                              ? controller.selectedCategoryName.value
                              : null,
                          items: controller.categories.map((e) => e['name'].toString()).toList(),
                          onChanged: (v) {
                            controller.setCategory(v);
                          },
                          hint: "Select Category", // It's safer to keep the hint
                        ),
                      ],
                    )),

                    SizedBox(height: 16.h),
                    _buildLabel('Job Type'),
                    _buildDropdown(
                      value: controller.selectedJobType.value,
                      items: controller.jobTypes,
                      onChanged: (v) => controller.selectedJobType.value = v,
                    ),

                    SizedBox(height: 16.h),
                    _buildLabel('Experience Level'),
                    _buildDropdown(
                      value: controller.selectedExperienceLevel.value,
                      items: controller.experienceLevels,
                      onChanged: (v) => controller.selectedExperienceLevel.value = v,
                    ),

                    SizedBox(height: 16.h),
                    _buildLabel('Job Level'),
                    _buildDropdown(
                      value: controller.selectedJobLevel.value,
                      items: controller.jobLevels,
                      onChanged: (v) => controller.selectedJobLevel.value = v,
                    ),

                    SizedBox(height: 16.h),
                    // --- SALARY ROW ---
                    Row(
                      children: [
                        Expanded(
                          child: _buildLabeledField('Min Salary', controller.minSalaryController),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildLabeledField('Max Salary', controller.maxSalaryController),
                        ),
                      ],
                    ),

                    SizedBox(height: 16.h),
                    _buildLabel('Job Location'),
                    CommonTextField(
                        controller: controller.jobLocationController,
                        hintText: 'Location'
                    ),

                    SizedBox(height: 16.h),
                    _buildLabel('Job Description'),
                    CommonTextField(
                        controller: controller.companyDescriptionController,
                        hintText: 'Description',
                        maxLines: 4
                    ),

                    SizedBox(height: 16.h),
                    _buildLabel('Deadline'),
                    CommonTextField(
                      controller: controller.applicationDeadlineController,
                      readOnly: true,
                      suffixIcon: const Icon(Icons.calendar_today, size: 18),
                      onTap: controller.selectDeadlineDate,
                    ),

                    SizedBox(height: 16.h),
                    _buildLabel('Skills'),
                    Wrap(
                      spacing: 8.w,
                      children: [
                        ...controller.skills.map((s) => Chip(
                          label: Text(s),
                          onDeleted: () => controller.removeSkill(s),
                          backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                        )),
                        ActionChip(
                            label: const Text("+ Add Skill"),
                            onPressed: controller.showAddSkillDialog
                        ),
                      ],
                    ),
                    SizedBox(height: 30.h),
                  ],
                ),
              ),
            ),

            // --- SUBMIT BUTTON ---
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                child: CommonButton(
                  titleText: controller.isLoading.value ? 'Reposting...' : 'Repost',
                  onTap: controller.isLoading.value ? null : controller.submitJobPost,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // Updated Image Picker Widget - Same pattern as PersonalInfo
  Widget _buildImagePicker(RepostController controller) {
    return Center(
      child: Stack(
        children: [
          GestureDetector(
            onTap: ()=>controller.pickImage(),
            child: Container(
              height: 160.h,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.borderColor),
                color: Colors.grey[100],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Obx(() {
                  final hasSelectedImage = controller.selectedImage.value != null;
                  final hasExistingImage = controller.existingImageUrl.value.isNotEmpty;

                  if (hasSelectedImage) {
                    return Image.file(
                      controller.selectedImage.value!,
                      fit: BoxFit.fill,
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint("Error loading image: $error");
                        return const Icon(Icons.error, size: 40, color: Colors.red);
                      },
                    );
                  }
                  else if (hasExistingImage) {
                    return Image.network(
                      ApiEndPoint.imageUrl+controller.existingImageUrl.value,
                      fit: BoxFit.fill,
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint("Error loading network image: $error");
                        return const Icon(Icons.broken_image, size: 40, color: Colors.grey);
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                    );
                  }
                  else {
                    return const Icon(Icons.add_a_photo_outlined, size: 40, color: Colors.grey);
                  }
                }),
              ),
            ),
          ),
          // Edit Icon Overlay
          Positioned(
            bottom: 8.h,
            right: 8.w,
            child: GestureDetector(
              onTap: ()=>controller.pickImage(),
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: const BoxDecoration(
                    color: AppColors.primaryColor,
                    shape: BoxShape.circle
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildLabeledField(String label, TextEditingController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        CommonTextField(controller: ctrl, keyboardType: TextInputType.number),
      ],
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: EdgeInsets.only(bottom: 8.h),
    child: CommonText(text: text, fontSize: 14.sp, fontWeight: FontWeight.w600),
  );

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required Function(String) onChanged,
    String hint = "Select",
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderColor),
          borderRadius: BorderRadius.circular(8.r)
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : null,
          hint: Text(hint),
          isExpanded: true,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => onChanged(v!),
        ),
      ),
    );
  }
}