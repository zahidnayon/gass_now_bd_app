import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gass_now_bd_app/views/splash_screen.dart';
import 'controller/auth_controller.dart';
import 'controller/customer_controller.dart';
import 'controller/supplier_controller.dart';
import 'views/auth/login_screen.dart';
import 'views/customer/customer_home.dart';
import 'views/supplier/supplier_home.dart';
import 'views/auth/register_screen.dart';
import 'views/customer/gas_list_screen.dart';
import 'views/customer/cart_screen.dart';
import 'views/customer/order_history_screen.dart';
import 'views/supplier/inventory_screen.dart';
import 'views/supplier/orders_screen.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(GasSupplyApp());
}

class GasSupplyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Gas Now',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: SplashScreen(), // Start with the splash screen
      getPages: [
        GetPage(name: '/login', page: () => LoginScreen()),
        GetPage(name: '/register', page: () => RegisterScreen()),
        GetPage(name: '/customer-home', page: () => CustomerHome()),
        GetPage(name: '/supplier-home', page: () => SupplierHome()),
        GetPage(name: '/gas-list', page: () => GasListScreen()),
        GetPage(name: '/cart', page: () => CartScreen()),
        GetPage(name: '/order-history', page: () => OrderHistoryScreen()),
        GetPage(name: '/inventory', page: () => InventoryScreen()),
        GetPage(name: '/supplier-orders', page: () => SupplierOrdersScreen()),
      ],
    );
  }
}

class AuthWrapper extends StatelessWidget {
  final AuthController authController = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (authController.isLoggedIn.value) {
        if (authController.userType.value == 'Customer') {
          Get.put(CustomerController());
          return CustomerHome();
        } else if (authController.userType.value == 'Supplier') {
          Get.put(SupplierController());
          return SupplierHome();
        }
      }
      return LoginScreen();
    });
  }
}
