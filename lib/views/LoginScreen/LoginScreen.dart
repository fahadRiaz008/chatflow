import 'package:chatflow/Controllers/LoginCtrl/Loginctrl.dart';
import 'package:chatflow/utils/CustomWidgets/custom_button.dart';
import 'package:chatflow/utils/CustomWidgets/custom_text_form_field.dart';
import 'package:chatflow/views/Dashboard/Dashboard.dart';
import 'package:chatflow/views/SignUpScreen/SignupScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Loginscreen extends StatelessWidget {
  Loginscreen({super.key});
  final Loginctrl Ctrl = Get.put(Loginctrl());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D9488), Color(0xFF134E4A), Colors.white70],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            child: SafeArea(
              child: Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.0),
                ),
                child: Padding(
                  padding: EdgeInsets.all(15.0),
                  child: Column(
                    // mainAxisAlignment: MainAxisAlignment.,
                    children: [
                      ClipOval(
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 100.0,
                          height: 100.0,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const Text(
                        "Welcome Back!",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "Login to continue",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 20.0),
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
                          // Add more validation logic if needed
                          return null;
                        },
                      ),
                      SizedBox(height: 10.0),
                      Obx(
                        () => CustomTextFormField(
                          controller: Ctrl.passwordCtrl,
                          hintText: 'Enter your password',
                          labelText: 'Password',
                          suffixIcon: Ctrl.isPasswordVisible.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                          onSuffixTap: Ctrl.togglePassword,
                          prefixIcon: Icons.lock,
                          obscureText: !Ctrl.isPasswordVisible.value,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            // Add more validation logic if needed
                            return null;
                          },
                        ),
                      ),
                      SizedBox(height: 20.0),
                      Obx(
                        () => CustomButton(
                          onPressed: () {
                            Ctrl.loginButton(
                              Ctrl.emailCtrl.text,
                              Ctrl.passwordCtrl.text,
                            );
                          },
                          child: Ctrl.isloading.value
                              ? CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  "LOGIN",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Don't have an account? "),
                          InkWell(
                            onTap: () {
                              Get.to(() => SignupScreen());
                            },
                            child: Text(
                              "Sign Up",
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
