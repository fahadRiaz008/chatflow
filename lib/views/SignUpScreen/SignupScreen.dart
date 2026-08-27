import 'package:chatflow/Controllers/SignUpCtrl/SignupCtrl.dart';
import 'package:chatflow/utils/CustomWidgets/custom_button.dart';
import 'package:chatflow/utils/CustomWidgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupScreen extends StatelessWidget {
  SignupScreen({super.key});

  final Signupctrl Ctrl = Get.put(Signupctrl());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D9488), Color(0xFF134E4A), Colors.white70],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: SafeArea(
              child: Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.0),
                ),
                margin: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 100.0,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Profile Picture
                      InkWell(
                        onTap: () async{
                          
                          await Ctrl.pickImage();

                        },
                        borderRadius: BorderRadius.circular(60),
                        child: Stack(
                          children: [
                            Obx(() => CircleAvatar(
                                radius: 55,
                                backgroundColor: const Color(0xFFE0F2F1),
                                backgroundImage: Ctrl.imageBytes.value != null
                                    ? MemoryImage(Ctrl.imageBytes.value!)
                                    : null,
                                child: ClipOval(
                                  child: Ctrl.imageBytes.value == null
                                      ? Image.asset(
                                          'assets/images/logo.png',
                                          width: 110,
                                          height: 110,
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                              ),
                            ),

                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0D9488),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      const Text(
                        "Add Profile Picture",
                        style: TextStyle(
                          color: Color(0xFF0D9488),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 15),
                      
                       Text(
                        "Welcome to ChatFlow!",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                    Hero(tag: 'sign', child: 
                      Text(
                        "Sign up to continue",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 16,
                        ),
                      ),
                      ),

                      const SizedBox(height: 20),

                      CustomTextFormField(
                        controller: Ctrl.nameCtrl,
                        hintText: 'Enter your name',
                        labelText: 'Name',
                        prefixIcon: Icons.person,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 10),

                      CustomTextFormField(
                        controller: Ctrl.emailCtrl,
                        hintText: 'Enter your email',
                        labelText: 'Email',
                        prefixIcon: Icons.email,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your email';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 10),

                      CustomTextFormField(
                        controller: Ctrl.numberCtrl,
                        hintText: "300 1234567",
                        labelText: 'Phone Number',
                        prefixIcon: Icons.phone,
                        prefixText: "+92  ",
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your phone number';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 10),

                      Obx(
                        () => CustomTextFormField(
                          controller: Ctrl.passwordCtrl,
                          hintText: 'Enter your password',
                          labelText: 'Password',
                          prefixIcon: Icons.lock,
                          suffixIcon: Ctrl.isPasswordVisible.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                          onSuffixTap: Ctrl.togglePassword,
                          obscureText: !Ctrl.isPasswordVisible.value,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            return null;
                          },
                        ),
                      ),

                      const SizedBox(height: 10),

                      Obx(
                        () => CustomTextFormField(
                          controller: Ctrl.confirmpassCtrl,
                          hintText: 'Confirm your password',
                          labelText: 'Confirm Password',
                          prefixIcon: Icons.lock,
                          suffixIcon: Ctrl.isConfirmPasswordVisible.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                          onSuffixTap: Ctrl.toggleConfirmPassword,
                          obscureText: !Ctrl.isConfirmPasswordVisible.value,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please confirm your password';
                            }

                            if (value != Ctrl.passwordCtrl.text) {
                              return 'Passwords do not match';
                            }

                            return null;
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      Obx(
                        () => CustomButton(
                          onPressed: () {
                            Ctrl.signupButton();
                          },
                          child: Ctrl.isLoading.value
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  "SIGN UP",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Already have an account? "),

                          GestureDetector(
                            onTap: () {
                              Get.back();
                            },
                            child: const Text(
                              "Login",
                              style: TextStyle(
                                color: Colors.deepPurple,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
