import 'package:chatflow/Controllers/EditProfileCtrl/EditProfileCtrl.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditProfileScreen extends StatelessWidget {
  final String uid;

  EditProfileScreen({super.key, required this.uid});

  late final EditProfileCtrl controller = Get.put(EditProfileCtrl(uid: uid));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ============================================================
      // APP BAR
      // ============================================================
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,

        centerTitle: false,

        foregroundColor: Colors.white,

        title: const Text(
          "Edit Profile",
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),

        iconTheme: const IconThemeData(color: Colors.white),
      ),

      // ============================================================
      // BODY
      // ============================================================
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),

        padding: const EdgeInsets.only(bottom: 40),

        child: Column(
          children: [
            // ======================================================
            // PROFILE HEADER
            // ======================================================
            Container(
              width: double.infinity,

              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,

                  colors: [AppColors.primary, AppColors.secondary],
                ),

                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),

              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 25, 20, 28),

                child: Column(
                  children: [
                    // Profile Image
                    Obx(
                      () => Container(
                        width: 118,
                        height: 118,

                        padding: const EdgeInsets.all(4),

                        decoration: BoxDecoration(
                          shape: BoxShape.circle,

                          color: Colors.white.withOpacity(0.20),

                          border: Border.all(
                            color: Colors.white.withOpacity(0.55),
                            width: 1.5,
                          ),
                        ),

                        child: CircleAvatar(
                          backgroundColor: AppColors.surface,

                          backgroundImage:
                              controller.profileImage.value.isNotEmpty
                              ? NetworkImage(controller.profileImage.value)
                              : null,

                          child: controller.profileImage.value.isEmpty
                              ? const Icon(
                                  Icons.person_rounded,
                                  size: 58,
                                  color: AppColors.primary,
                                )
                              : null,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    const Text(
                      "Profile Picture",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    const Text(
                      "Update your profile photo",
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),

                    const SizedBox(height: 12),

                    // Change Picture Button
                    Material(
                      color: Colors.white.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(20),

                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),

                        onTap: () {
                          controller.changeProfileImage();
                        },

                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),

                          child: Row(
                            mainAxisSize: MainAxisSize.min,

                            children: const [
                              Icon(
                                Icons.camera_alt_outlined,
                                color: Colors.white,
                                size: 17,
                              ),

                              SizedBox(width: 7),

                              Text(
                                "Change Photo",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ======================================================
            // PERSONAL INFORMATION TITLE
            // ======================================================
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),

              child: Align(
                alignment: Alignment.centerLeft,

                child: Text(
                  "Personal Information",

                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ======================================================
            // FORM CARD
            // ======================================================
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),

              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: AppColors.surface,

                borderRadius: BorderRadius.circular(22),

                border: Border.all(color: AppColors.divider.withOpacity(0.60)),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),

              child: Column(
                children: [
                  // ==================================================
                  // NAME
                  // ==================================================
                  _customTextField(
                    controller: controller.nameCtrl,

                    label: "Full Name",

                    hint: "Enter your full name",

                    icon: Icons.person_outline_rounded,
                  ),

                  const SizedBox(height: 16),

                  // ==================================================
                  // EMAIL
                  // ==================================================
                  _customTextField(
                    controller: controller.emailCtrl,

                    label: "Email Address",

                    hint: "Enter your email address",

                    icon: Icons.email_outlined,

                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 16),

                  // ==================================================
                  // PHONE
                  // ==================================================
                  _customTextField(
                    controller: controller.numbrCtrl,

                    label: "Phone Number",

                    hint: "Enter your phone number",

                    icon: Icons.phone_outlined,

                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ======================================================
            // SAVE SECTION TITLE
            // ======================================================
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),

              child: Align(
                alignment: Alignment.centerLeft,

                child: Text(
                  "Save Changes",

                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ======================================================
            // SAVE BUTTON
            // ======================================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),

              child: Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: 56,

                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.updateProfile,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,

                      disabledBackgroundColor: AppColors.primary.withOpacity(
                        0.65,
                      ),

                      foregroundColor: Colors.white,

                      elevation: 0,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),

                    child: controller.isLoading.value
                        ? const SizedBox(
                            width: 24,
                            height: 24,

                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,

                            children: const [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 21,
                              ),

                              SizedBox(width: 9),

                              Text(
                                "Save Changes",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // ======================================================
            // SECURITY NOTE
            // ======================================================
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),

              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(
                color: AppColors.secondary.withOpacity(0.06),

                borderRadius: BorderRadius.circular(16),

                border: Border.all(
                  color: AppColors.secondary.withOpacity(0.12),
                ),
              ),

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Container(
                    width: 34,
                    height: 34,

                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.10),

                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.secondary,
                      size: 19,
                    ),
                  ),

                  const SizedBox(width: 11),

                  const Expanded(
                    child: Text(
                      "Your profile information is securely "
                      "stored and will be updated after saving.",
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CUSTOM TEXT FIELD
  // ============================================================

  Widget _customTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        // Label
        Text(
          label,

          style: const TextStyle(
            color: AppColors.text,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 7),

        // Text Field
        TextFormField(
          controller: controller,

          keyboardType: keyboardType,

          style: const TextStyle(
            color: AppColors.text,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),

          cursorColor: AppColors.primary,

          decoration: InputDecoration(
            hintText: hint,

            hintStyle: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
            ),

            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 5, right: 3),

              child: Icon(icon, color: AppColors.secondary, size: 21),
            ),

            prefixIconConstraints: const BoxConstraints(minWidth: 48),

            filled: true,

            fillColor: AppColors.background,

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 16,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),

              borderSide: BorderSide(
                color: AppColors.divider.withOpacity(0.70),
              ),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),

              borderSide: BorderSide(
                color: AppColors.divider.withOpacity(0.70),
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),

              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.7,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
