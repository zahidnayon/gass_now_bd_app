import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/auth_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  _navigateToHome() async {
    // Wait a bit to ensure AuthController is initialized
    await Future.delayed(Duration(milliseconds: 500));

    try {
      print('🔍 Splash - Waiting for AuthController...');

      // Wait for controller to be available
      int attempts = 0;
      AuthController? authController;

      while (authController == null && attempts < 10) {
        try {
          authController = Get.find<AuthController>();
        } catch (e) {
          attempts++;
          await Future.delayed(Duration(milliseconds: 200));
        }
      }

      if (authController == null) {
        print('❌ Splash - AuthController not found after retries');
        Get.offAllNamed('/login');
        return;
      }

      print('🔍 Splash - Found AuthController after $attempts attempts');
      print('   isLoggedIn: ${authController.isLoggedIn.value}');
      print('   userType: ${authController.userType.value}');

      // Wait 2 more seconds to show splash
      await Future.delayed(Duration(milliseconds: 1500));

      // Navigate based on login status and user type
      if (authController.isLoggedIn.value) {
        String userType = authController.userType.value.toUpperCase().trim();

        print('🔍 Splash - User type: $userType');

        if (userType.contains('CUSTOMER') || userType == 'CUSTOMER') {
          print('🔵 Splash - Redirecting to CUSTOMER HOME');
          Get.offAllNamed('/customer-home');
        } else if (userType.contains('SUPPLIER') || userType == 'SUPPLIER') {
          print('🟠 Splash - Redirecting to SUPPLIER HOME');
          Get.offAllNamed('/supplier-home');
        } else {
          print('⚠️ Splash - Unknown user type: $userType, redirecting to login');
          Get.offAllNamed('/login');
        }
      } else {
        print('❌ Splash - Not logged in, redirecting to login');
        Get.offAllNamed('/login');
      }
    } catch (e) {
      print('❌ Splash Error: $e');
      Get.offAllNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_gas_station,
              size: 120,
              color: Colors.orange.shade700,
            ),
            SizedBox(height: 24),
            Text(
              "Gas Now",
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade800,
              ),
            ),
            SizedBox(height: 12),
            Text(
              "Your Trusted Gas Delivery Partner in Bangladesh",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: 50),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
            ),
          ],
        ),
      ),
    );
  }
}