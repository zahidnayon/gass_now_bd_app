// controllers/supplier_controller.dart
import 'package:get/get.dart';
import '../models/gas_cylinder_model.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

class SupplierController extends GetxController {
  var isLoading = false.obs;
  var inventory = <GasCylinder>[].obs;
  var orders = <Order>[].obs;
  var totalEarnings = 0.0.obs;
  var filteredOrders = <Order>[].obs;
  var currentFilter = 'All'.obs;

  @override
  void onInit() {
    super.onInit();
    loadInventory();
    loadOrders();
    calculateTotalEarnings();
  }

  void loadInventory() async {
    try {
      isLoading.value = true;
      final response = await ApiService.getProducts(); // Assuming this returns supplier's products

      inventory.value = response
          .map((item) => GasCylinder.fromJson(item))
          .toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load inventory: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void loadOrders() async {
    try {
      final response = await ApiService.getOrders(); // Assuming this returns supplier's orders
      orders.value = response.map((item) => Order.fromJson(item)).toList();

      // Apply current filter
      filterOrders(currentFilter.value);

      // Calculate total earnings
      calculateTotalEarnings();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load orders: $e');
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

  void calculateTotalEarnings() {
    totalEarnings.value = orders
        .where((order) => order.status == 'Delivered')
        .fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  Future<void> updateOrderStatus(String orderID, String status) async {
    try {
      await ApiService.request('/Order', 'PUT', body: {
        'orderID': orderID,
        'status': status,
      });

      // Update local order status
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

      loadOrders(); // Reload orders to get updated data
      Get.snackbar('Success', 'Order status updated!');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update order status: $e');
    }
  }

  Future<void> addInventoryItem(Map<String, dynamic> itemData) async {
    try {
      isLoading.value = true;

      await ApiService.request('/Product', 'POST', body: itemData);

      loadInventory(); // Reload inventory
      Get.snackbar('Success', 'Inventory item added!');
    } catch (e) {
      Get.snackbar('Error', 'Failed to add inventory item: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateInventoryQuantity(String inventoryID, int newQuantity) async {
    try {
      await ApiService.request('/Product', 'PUT', body: {
        'supplierInventoryID': inventoryID,
        'quantityAvailable': newQuantity,
      });

      // Update local inventory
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

      Get.snackbar('Success', 'Inventory quantity updated!');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update inventory quantity: $e');
    }
  }

  // New method to update inventory price
  Future<void> updateInventoryPrice(String inventoryID, double newPrice) async {
    try {
      await ApiService.request('/Product', 'PUT', body: {
        'supplierInventoryID': inventoryID,
        'pricePerCylinder': newPrice,
      });

      // Update local inventory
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

      Get.snackbar('Success', 'Price updated successfully!');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update price: $e');
    }
  }

  // Method to delete inventory item
  Future<void> deleteInventoryItem(String inventoryID) async {
    try {
      await ApiService.request('/Product/$inventoryID', 'DELETE');

      // Remove from local inventory
      inventory.removeWhere((item) => item.supplierInventoryID == inventoryID);

      Get.snackbar('Success', 'Inventory item deleted!');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete inventory item: $e');
    }
  }

  // Method to get low stock items
  List<GasCylinder> getLowStockItems() {
    return inventory.where((item) => item.quantityAvailable > 0 && item.quantityAvailable <= 10).toList();
  }

  // Method to get out of stock items
  List<GasCylinder> getOutOfStockItems() {
    return inventory.where((item) => item.quantityAvailable == 0).toList();
  }

  // Method to get pending orders count
  int getPendingOrdersCount() {
    return orders.where((order) => order.status == 'Pending').length;
  }

  // Method to get confirmed orders count
  int getConfirmedOrdersCount() {
    return orders.where((order) => order.status == 'Confirmed').length;
  }

  // Method to get delivered orders count
  int getDeliveredOrdersCount() {
    return orders.where((order) => order.status == 'Delivered').length;
  }

  // Method to get cancelled orders count
  int getCancelledOrdersCount() {
    return orders.where((order) => order.status == 'Cancelled').length;
  }

  // Method to get today's orders
  List<Order> getTodaysOrders() {
    final today = DateTime.now();
    return orders.where((order) =>
    order.orderDate.day == today.day &&
        order.orderDate.month == today.month &&
        order.orderDate.year == today.year
    ).toList();
  }

  // Method to get this month's earnings
  double getThisMonthEarnings() {
    final now = DateTime.now();
    return orders
        .where((order) =>
    order.status == 'Delivered' &&
        order.orderDate.month == now.month &&
        order.orderDate.year == now.year)
        .fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  // Method to get inventory value (total worth of all inventory)
  double getTotalInventoryValue() {
    return inventory.fold(0.0, (sum, item) =>
    sum + (item.pricePerCylinder * item.quantityAvailable));
  }

  // Method to search inventory by company name
  List<GasCylinder> searchInventory(String query) {
    if (query.isEmpty) return inventory;

    return inventory.where((item) =>
    item.gasCompanyName.toLowerCase().contains(query.toLowerCase()) ||
        item.sizeInKg.toString().contains(query)
    ).toList();
  }

  // Method to sort inventory by different criteria
  void sortInventory(String sortBy) {
    List<GasCylinder> sortedList = List.from(inventory);

    switch (sortBy) {
      case 'name':
        sortedList.sort((a, b) => a.gasCompanyName.compareTo(b.gasCompanyName));
        break;
      case 'price_low':
        sortedList.sort((a, b) => a.pricePerCylinder.compareTo(b.pricePerCylinder));
        break;
      case 'price_high':
        sortedList.sort((a, b) => b.pricePerCylinder.compareTo(a.pricePerCylinder));
        break;
      case 'stock_low':
        sortedList.sort((a, b) => a.quantityAvailable.compareTo(b.quantityAvailable));
        break;
      case 'stock_high':
        sortedList.sort((a, b) => b.quantityAvailable.compareTo(a.quantityAvailable));
        break;
      case 'size':
        sortedList.sort((a, b) => a.sizeInKg.compareTo(b.sizeInKg));
        break;
    }

    inventory.value = sortedList;
  }

  // Method to bulk update prices (e.g., increase all prices by a percentage)
  Future<void> bulkUpdatePrices(double percentageIncrease) async {
    try {
      isLoading.value = true;

      for (var item in inventory) {
        double newPrice = item.pricePerCylinder * (1 + percentageIncrease / 100);
        await updateInventoryPrice(item.supplierInventoryID, newPrice);
      }

      loadInventory(); // Reload to get updated data
      Get.snackbar('Success', 'All prices updated by ${percentageIncrease.toStringAsFixed(1)}%');
    } catch (e) {
      Get.snackbar('Error', 'Failed to bulk update prices: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Method to export inventory data (placeholder)
  Map<String, dynamic> exportInventoryData() {
    return {
      'inventory': inventory.map((item) => {
        'gasCompanyName': item.gasCompanyName,
        'sizeInKg': item.sizeInKg,
        'quantityAvailable': item.quantityAvailable,
        'pricePerCylinder': item.pricePerCylinder,
      }).toList(),
      'exportDate': DateTime.now().toIso8601String(),
      'totalItems': inventory.length,
      'totalValue': getTotalInventoryValue(),
      'lowStockItems': getLowStockItems().length,
      'outOfStockItems': getOutOfStockItems().length,
    };
  }
}