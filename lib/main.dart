import 'package:flutter/material.dart';
import 'package:gass_now_bd_app/controller/product_controller.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import all screens and controllers
import 'views/splash_screen.dart';
import 'views/auth/login_screen.dart';
import 'views/auth/register_screen.dart';
import 'views/customer/customer_home.dart';
import 'views/customer/gas_list_screen.dart';
import 'views/customer/cart_screen.dart';
import 'views/customer/order_history_screen.dart';
import 'views/customer/customer_profile_screen.dart';
import 'views/supplier/product_list_screen.dart';
import 'views/supplier/supplier_home.dart';
import 'views/supplier/inventory_screen.dart';
import 'views/supplier/orders_screen.dart';
import 'views/supplier/supplier_profile_screen.dart';

import 'controller/auth_controller.dart';
import 'controller/customer_controller.dart';
import 'controller/supplier_controller.dart';
import 'controller/profile_controller.dart';
import 'utils/app_theme.dart';
import 'utils/responsive_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();

  // Initialize AuthController BEFORE running the app
  Get.put(AuthController(), permanent: true);

  // Wait a moment for controller to initialize
  await Future.delayed(Duration(milliseconds: 500));

  runApp(GasSupplyApp());
}

class GasSupplyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Gas Now BD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: SplashScreen(),
      getPages: [
        // Auth Routes
        GetPage(name: '/login', page: () => LoginScreen()),
        GetPage(name: '/register', page: () => RegisterScreen()),

        // ============ CUSTOMER ROUTES ============
        GetPage(
          name: '/customer-home',
          page: () {
            print('👥 NAVIGATING TO CUSTOMER HOME');
            return CustomerHome();
          },
          binding: BindingsBuilder(() {
            print('👥 BINDING CUSTOMER CONTROLLER');
            if (!Get.isRegistered<CustomerController>()) {
              Get.put(CustomerController(), permanent: false);
            }
          }),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: '/gas-list',
          page: () => GasListScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<CustomerController>()) {
              Get.put(CustomerController(), permanent: false);
            }
          }),
        ),
        GetPage(name: '/cart', page: () => CartScreen()),
        GetPage(
          name: '/order-history',
          page: () => OrderHistoryScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<CustomerController>()) {
              Get.put(CustomerController(), permanent: false);
            }
          }),
        ),
        GetPage(
          name: '/customer-profile',
          page: () => CustomerProfileScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<ProfileController>()) {
              Get.put(ProfileController(), permanent: false);
            }
          }),
        ),

        // ============ SUPPLIER ROUTES ============
        GetPage(
          name: '/supplier-home',
          page: () {
            print('🟠 NAVIGATING TO SUPPLIER HOME');
            return SupplierHome();
          },
          binding: BindingsBuilder(() {
            print('🟠 BINDING SUPPLIER CONTROLLER');
            // ✅ IMPORTANT: Keep SupplierController in memory while on supplier routes
            if (!Get.isRegistered<SupplierController>()) {
              Get.put(SupplierController(), permanent: false);
            }
          }),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: '/inventory',
          page: () => InventoryScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<SupplierController>()) {
              Get.put(SupplierController(), permanent: false);
            }
          }),
        ),
        GetPage(
          name: '/supplier-orders',
          page: () => SupplierOrdersScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<SupplierController>()) {
              Get.put(SupplierController(), permanent: false);
            }
          }),
        ),
        GetPage(
          name: '/supplier-profile',
          page: () => SupplierProfileScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<ProfileController>()) {
              Get.put(ProfileController(), permanent: false);
            }
          }),
        ),
        GetPage(
          name: '/products',
          page: () => ProductsListScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<ProductController>()) {
              Get.put(ProductController(), permanent: false);
            }
          }),
        ),
      ],
    );
  }
}