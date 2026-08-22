import 'package:chatflow/Controllers/SplashCtrl.dart/SplashCtrl.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Splashscreen extends StatelessWidget {
 Splashscreen({super.key});
  final SplashCtrl splashCtrl = Get.put(SplashCtrl());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(color: AppColors.primary),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              
              Image.asset(
                'assets/images/logo.png',
                width: 200,
                height: 200,
                filterQuality: FilterQuality.high,
              ),
               SizedBox(height: 20),
              const CircularProgressIndicator(color: AppColors.secondary),
            ],
          ),
        ),
      ),
    );
  }
}
