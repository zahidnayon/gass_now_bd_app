import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gas_cylinder_model.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

class SupplierController extends GetxController {
  // Observable state
  var isLoading = false.obs;
  var inventory = <GasCylinder>[].obs;
  var orders = <Order>[].obs;
  var filteredOrders = <Order>[].obs;
  var currentFilter = 'All'.obs;
  var totalEarnings = 0.0.obs;
  var isSupplierSetup = false.obs;

  @override
  void onInit() {
    super.onInit();
    print('🏭 SupplierController initialized');
    _verifySupplierSetup();
  }

  @override
  void onClose() {
    super.onClose();
    print('🏭 SupplierController closed');
  }

  // ============ Supplier Setup Verification ============
  /// Verify that the supplier account exists in database
  Future<void> _verifySupplierSetup() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final supplierId = prefs.getString('user_id');

      if (supplierId == null || supplierId.isEmpty) {
        print('❌ No supplier ID found in preferences');
        isSupplierSetup.value = false;
        return;
      }

      print('🔍 Verifying supplier setup for ID: $supplierId');

      // Try to get profile - this verifies supplier exists
      final response = await ApiService.getUserProfile();
      if (response != null) {
        print('✅ Supplier setup verified');
        isSupplierSetup.value = true;
      } else {
        print('⚠️ Supplier profile returned null');
        isSupplierSetup.value = false;
      }
    } catch (e) {
      print('⚠️ Supplier verification failed: $e');
      isSupplierSetup.value = false;
    }
  }

  // ============ Inventory Management ============
  Future<void> loadInventory({bool refresh = false}) async {
    try {
      isLoading.value = true;
      final prefs = await SharedPreferences.getInstance();
      final supplierId = prefs.getString('user_id');

      print('📦 Loading inventory for supplier: $supplierId');

      final response = await ApiService.getInventory();

      final allItems = response
          .map((item) => GasCylinder.fromJson(item))
          .where((item) =>
      supplierId == null ||
          supplierId.isEmpty ||
          item.supplierID == supplierId)
          .toList();

      inventory.value = allItems;
      print('✅ Loaded ${inventory.length} inventory items');
    } on ApiException catch (e) {
      print('❌ API Error loading inventory: ${e.message}');
      if (refresh) {
        Get.snackbar('Error', 'Failed to load inventory: ${e.message}');
      }
    } catch (e) {
      print('❌ Error loading inventory: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addInventoryItem(Map<String, dynamic> itemData) async {
    try {
      isLoading.value = true;
      final prefs = await SharedPreferences.getInstance();
      final supplierId = prefs.getString('user_id');

      if (supplierId == null || supplierId.isEmpty) {
        Get.snackbar('Error', 'Supplier ID not found. Please login again.');
        return;
      }

      // ✅ Verify supplier is setup before adding
      if (!isSupplierSetup.value) {
        print('⚠️ Supplier not properly set up in database');
        Get.snackbar(
          'Setup Required',
          'Your supplier account needs to be activated. Please contact support.',
          backgroundColor: Colors.orange.shade100,
          colorText: Colors.orange.shade800,
          duration: Duration(seconds: 4),
        );
        return;
      }

      final dataWithSupplier = {
        ...itemData,
        'supplierID': supplierId,
      };

      print('📦 Adding inventory item: $dataWithSupplier');
      print('📦 Supplier ID being sent: $supplierId');

      // ✅ FIXED: Use addInventoryItem instead of addInventory
      await ApiService.addInventoryItem(dataWithSupplier);

      // Reload inventory after addition
      await loadInventory();

      Get.snackbar(
        'Success',
        'Inventory item added successfully!',
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
        duration: Duration(seconds: 2),
      );
    } on ApiException catch (e) {
      print('❌ API Error adding inventory: ${e.message}');

      // Check if it's a foreign key error
      if (e.message.contains('FOREIGN KEY') ||
          e.message.contains('SupplierID')) {
        Get.snackbar(
          'Setup Error',
          'Supplier account not found. Please contact support or re-register.',
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade800,
          duration: Duration(seconds: 4),
        );
        isSupplierSetup.value = false;
      } else {
        Get.snackbar('Error', e.message);
      }
    } catch (e) {
      print('❌ Error adding inventory: $e');
      Get.snackbar('Error', 'Failed to add inventory item: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateInventoryQuantity(String inventoryID, int newQuantity) async {
    try {
      isLoading.value = true;

      // ✅ FIXED: Use updateInventoryItem instead of updateInventory
      await ApiService.updateInventoryItem(
        inventoryID,
        {'quantityAvailable': newQuantity},
      );

      final itemIndex = inventory.indexWhere((item) => item.supplierInventoryID == inventoryID);
      if (itemIndex != -1) {
        inventory[itemIndex] = GasCylinder(
          supplierInventoryID: inventory[itemIndex].supplierInventoryID,
          supplierID: inventory[itemIndex].supplierID,
          gasCompanyName: inventory[itemIndex].gasCompanyName,
          sizeInKg: inventory[itemIndex].sizeInKg,
          quantityAvailable: newQuantity,
          pricePerCylinder: inventory[itemIndex].pricePerCylinder,
          supplierName: inventory[itemIndex].supplierName,
          rating: inventory[itemIndex].rating,
        );
        inventory.refresh();
      }

      Get.snackbar(
        'Success',
        'Stock updated to $newQuantity cylinders',
        backgroundColor: Colors.blue.shade100,
        colorText: Colors.blue.shade800,
        duration: Duration(seconds: 2),
      );
    } on ApiException catch (e) {
      print('❌ API Error updating quantity: ${e.message}');
      Get.snackbar('Error', e.message);
    } catch (e) {
      print('❌ Error updating quantity: $e');
      Get.snackbar('Error', 'Failed to update stock');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateInventoryPrice(String inventoryID, double newPrice) async {
    try {
      isLoading.value = true;

      // ✅ FIXED: Use updateInventoryItem instead of updateInventory
      await ApiService.updateInventoryItem(
        inventoryID,
        {'pricePerCylinder': newPrice},
      );

      final itemIndex = inventory.indexWhere((item) => item.supplierInventoryID == inventoryID);
      if (itemIndex != -1) {
        inventory[itemIndex] = GasCylinder(
          supplierInventoryID: inventory[itemIndex].supplierInventoryID,
          supplierID: inventory[itemIndex].supplierID,
          gasCompanyName: inventory[itemIndex].gasCompanyName,
          sizeInKg: inventory[itemIndex].sizeInKg,
          quantityAvailable: inventory[itemIndex].quantityAvailable,
          pricePerCylinder: newPrice,
          supplierName: inventory[itemIndex].supplierName,
          rating: inventory[itemIndex].rating,
        );
        inventory.refresh();
      }

      Get.snackbar(
        'Success',
        'Price updated to ৳${newPrice.toStringAsFixed(2)}',
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
        duration: Duration(seconds: 2),
      );
    } on ApiException catch (e) {
      print('❌ API Error updating price: ${e.message}');
      Get.snackbar('Error', e.message);
    } catch (e) {
      print('❌ Error updating price: $e');
      Get.snackbar('Error', 'Failed to update price');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteInventoryItem(String inventoryID) async {
    try {
      // ✅ FIXED: Use deleteInventoryItem instead of deleteInventory
      await ApiService.deleteInventoryItem(inventoryID);
      inventory.removeWhere((item) => item.supplierInventoryID == inventoryID);
      Get.snackbar(
        'Success',
        'Item deleted successfully!',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
      );
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message);
    }
  }

  // ============ Order Management ============
  /// Load orders with better error handling
  Future<void> loadOrders({bool refresh = false}) async {
    try {
      isLoading.value = true;
      final prefs = await SharedPreferences.getInstance();
      final supplierId = prefs.getString('user_id');

      print('📋 Loading supplier orders');

      List<Order> allOrders = [];

      try {
        // Try the supplier-orders endpoint first
        final response = await ApiService.getSupplierOrders();
        allOrders = response
            .map((item) => Order.fromJson(item))
            .where((order) =>
        supplierId == null ||
            supplierId.isEmpty ||
            order.supplierID == supplierId)
            .toList();

        print('✅ Loaded ${allOrders.length} orders from /Order/supplier-orders');
      } catch (e) {
        print('⚠️ /Order/supplier-orders failed: $e');
        print('🔄 Falling back to /Order/my-orders endpoint...');

        try {
          // Fallback to my-orders if supplier-orders fails
          final response = await ApiService.getMyOrders();
          allOrders = response
              .map((item) => Order.fromJson(item))
              .where((order) =>
          supplierId == null ||
              supplierId.isEmpty ||
              order.supplierID == supplierId)
              .toList();

          print('✅ Loaded ${allOrders.length} orders from /Order/my-orders (fallback)');
        } catch (e2) {
          print('❌ Both endpoints failed. Starting with empty orders list.');
          allOrders = [];

          // Show warning but don't crash
          if (refresh) {
            Get.snackbar(
              'Warning',
              'Could not load orders. Please try again later.',
              backgroundColor: Colors.orange.shade100,
              colorText: Colors.orange.shade800,
              duration: Duration(seconds: 3),
            );
          }
        }
      }

      // Sort by date (newest first)
      allOrders.sort((a, b) => b.orderDate.compareTo(a.orderDate));

      orders.value = allOrders;
      filterOrders(currentFilter.value);
      _calculateTotalEarnings();

      print('✅ Final order count: ${orders.length}');
    } catch (e) {
      print('❌ Unexpected error loading orders: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void filterOrders(String status) {
    currentFilter.value = status;
    if (status == 'All') {
      filteredOrders.value = orders;
    } else {
      filteredOrders.value = orders.where((order) => order.status == status).toList();
    }
  }

  Future<void> updateOrderStatus(String orderID, String status) async {
    try {
      await ApiService.updateOrderStatus(orderID, status);

      final orderIndex = orders.indexWhere((order) => order.orderID == orderID);
      if (orderIndex != -1) {
        orders[orderIndex] = Order(
          orderID: orders[orderIndex].orderID,
          customerID: orders[orderIndex].customerID,
          supplierID: orders[orderIndex].supplierID,
          orderDate: orders[orderIndex].orderDate,
          totalAmount: orders[orderIndex].totalAmount,
          deliveryCharge: orders[orderIndex].deliveryCharge,
          status: status,
          orderDetails: orders[orderIndex].orderDetails,
        );
        orders.refresh();
      }

      filterOrders(currentFilter.value);
      _calculateTotalEarnings();

      Get.snackbar(
        'Success',
        'Order status updated to $status',
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
        duration: Duration(seconds: 2),
      );
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message);
    }
  }

  void _calculateTotalEarnings() {
    totalEarnings.value = orders
        .where((order) => order.status == 'Delivered')
        .fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  // ============ Inventory & Order Stats ============
  int get pendingOrdersCount => orders.where((order) => order.status == 'Pending').length;
  int get confirmedOrdersCount => orders.where((order) => order.status == 'Confirmed').length;
  int get deliveredOrdersCount => orders.where((order) => order.status == 'Delivered').length;
  int get cancelledOrdersCount => orders.where((order) => order.status == 'Cancelled').length;

  int get lowStockCount => inventory.where((item) => item.quantityAvailable > 0 && item.quantityAvailable <= 10).length;
  int get outOfStockCount => inventory.where((item) => item.quantityAvailable == 0).length;
  double get totalInventoryValue => inventory.fold(0.0, (sum, item) => sum + (item.pricePerCylinder * item.quantityAvailable.toDouble()));

  GasCylinder? findInventoryItem(String id) {
    try {
      return inventory.firstWhere((item) => item.supplierInventoryID == id);
    } catch (e) {
      return null;
    }
  }

  Order? findOrder(String id) {
    try {
      return orders.firstWhere((order) => order.orderID == id);
    } catch (e) {
      return null;
    }
  }

  List<GasCylinder> searchInventory(String query) {
    if (query.isEmpty) return inventory;
    return inventory
        .where((item) =>
    item.gasCompanyName.toLowerCase().contains(query.toLowerCase()) ||
        item.sizeInKg.toString().contains(query))
        .toList();
  }

  List<Order> getOrdersByStatus(String status) {
    return orders.where((order) => order.status == status).toList();
  }

  double getMonthEarnings(int month, int year) {
    return orders
        .where((order) =>
    order.status == 'Delivered' &&
        order.orderDate.month == month &&
        order.orderDate.year == year)
        .fold(0.0, (sum, order) => sum + order.totalAmount);
  }
}