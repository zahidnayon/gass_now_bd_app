import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gas_cylinder_model.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

class CustomerController extends GetxController {
  // Observable state variables
  var isLoading = false.obs;
  var gasCylinders = <GasCylinder>[].obs;
  var cartItems = <CartItem>[].obs;
  var orders = <Order>[].obs;
  var selectedAddress = ''.obs;
  var currentPage = 0.obs;
  var hasMoreData = true.obs;

  static const int _pageSize = 10;

  @override
  void onInit() {
    super.onInit();
    print('👥 CustomerController initialized');
  }

  @override
  void onClose() {
    super.onClose();
    print('👥 CustomerController closed');
  }

  // ============ Gas Cylinders / Products ============
  /// Load all available gas cylinders using GET /api/Product
  /// This endpoint returns all supplier inventory available for customers
  Future<void> loadGasCylinders({bool refresh = false}) async {
    try {
      if (refresh) {
        currentPage.value = 0;
        hasMoreData.value = true;
        gasCylinders.clear();
      }

      isLoading.value = true;

      print('🛒 Fetching all available products (customer view)');

      // ✅ USE CORRECT ENDPOINT: GET /api/Product
      // This returns all supplier inventory available for purchase
      final response = await ApiService.getProducts();

      final cylinders = response
          .map((item) => GasCylinder.fromJson(item))
          .where((item) => item.quantityAvailable > 0)
          .toList();

      if (refresh) {
        gasCylinders.value = cylinders;
      } else {
        gasCylinders.addAll(cylinders);
      }

      currentPage.value++;

      print('✅ Loaded ${gasCylinders.length} available gas cylinders');

      if (refresh && cylinders.isNotEmpty) {
        Get.snackbar(
          'Success',
          'Loaded ${cylinders.length} products',
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade800,
          duration: Duration(seconds: 2),
        );
      }
    } on ApiException catch (e) {
      print('❌ API Error: ${e.message}');
      Get.snackbar('Error', 'Failed to load products: ${e.message}');
    } catch (e) {
      print('❌ Error loading gas cylinders: $e');
      Get.snackbar('Error', 'Failed to load gas cylinders: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load more products for pagination
  void loadMoreCylinders() {
    if (!isLoading.value && hasMoreData.value) {
      loadGasCylinders();
    }
  }

  // ============ Cart Management ============
  /// Add product to cart
  void addToCart(GasCylinder gasCylinder, int quantity) {
    try {
      final existingIndex = cartItems.indexWhere(
            (item) =>
        item.gasCylinder.supplierInventoryID ==
            gasCylinder.supplierInventoryID,
      );

      if (existingIndex >= 0) {
        cartItems[existingIndex].quantity += quantity;
        cartItems.refresh();
        print('✅ Updated cart item quantity: ${cartItems[existingIndex].quantity}');
      } else {
        cartItems.add(CartItem(gasCylinder: gasCylinder, quantity: quantity));
        print('✅ Added new item to cart');
      }

      Get.snackbar(
        'Success',
        'Added to cart!',
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
        duration: Duration(seconds: 2),
      );
    } catch (e) {
      print('❌ Error adding to cart: $e');
      Get.snackbar('Error', 'Failed to add to cart: $e');
    }
  }

  /// Remove item from cart by index
  void removeFromCart(int index) {
    try {
      if (index < 0 || index >= cartItems.length) {
        Get.snackbar('Error', 'Invalid item index');
        return;
      }

      final itemName = cartItems[index].gasCylinder.gasCompanyName;
      cartItems.removeAt(index);

      Get.snackbar(
        'Removed',
        'Removed $itemName from cart',
        duration: Duration(seconds: 1),
      );
    } catch (e) {
      print('❌ Error removing item: $e');
      Get.snackbar('Error', 'Failed to remove item: $e');
    }
  }

  /// Update quantity of item in cart
  void updateCartQuantity(int index, int quantity) {
    try {
      if (quantity > 0 && index < cartItems.length && index >= 0) {
        cartItems[index].quantity = quantity;
        cartItems.refresh();
        print('✅ Updated item quantity to: $quantity');
      }
    } catch (e) {
      print('❌ Error updating quantity: $e');
    }
  }

  /// Clear entire cart
  void clearCart() {
    cartItems.clear();
    selectedAddress.value = '';
    print('✅ Cart cleared');
  }

  /// Get total cart value
  double get cartTotal =>
      cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Get number of items in cart
  int get cartItemCount => cartItems.length;

  // ============ Orders ============
  /// Load orders for current customer using GET /api/Order/my-orders
  Future<void> loadOrders({bool refresh = false}) async {
    try {
      if (refresh) {
        orders.clear();
      }

      isLoading.value = true;
      final prefs = await SharedPreferences.getInstance();
      final customerId = prefs.getString('user_id');

      print('📦 Loading orders for customer: $customerId');

      // ✅ USE CORRECT ENDPOINT: GET /api/Order/my-orders
      final response = await ApiService.getMyOrders();

      List<Order> allOrders = response
          .map((item) => Order.fromJson(item))
          .where((order) =>
      customerId == null ||
          customerId.isEmpty ||
          order.customerID == customerId)
          .toList();

      // Sort by date (newest first)
      allOrders.sort((a, b) => b.orderDate.compareTo(a.orderDate));

      orders.value = allOrders;

      print('✅ Loaded ${orders.length} orders');

      if (refresh && orders.isNotEmpty) {
        Get.snackbar(
          'Success',
          'Loaded ${orders.length} orders',
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade800,
          duration: Duration(seconds: 2),
        );
      }
    } on ApiException catch (e) {
      print('❌ Error loading orders: ${e.message}');
      if (refresh) {
        Get.snackbar('Error', 'Failed to load orders: ${e.message}');
      }
    } catch (e) {
      print('❌ Error: $e');
      if (refresh) {
        Get.snackbar('Error', 'Failed to load orders: $e');
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Place a new order using POST /api/Order
  Future<void> placeOrder() async {
    if (cartItems.isEmpty) {
      Get.snackbar('Error', 'Cart is empty');
      return;
    }
    if (selectedAddress.value.isEmpty) {
      Get.snackbar('Error', 'Please select a delivery address');
      return;
    }

    try {
      isLoading.value = true;

      final orderData = {
        'items': cartItems
            .map((item) => {
          'supplierInventoryID': item.gasCylinder.supplierInventoryID,
          'quantity': item.quantity,
          'price': item.gasCylinder.pricePerCylinder,
        })
            .toList(),
        'totalAmount': cartTotal,
        'deliveryAddress': selectedAddress.value,
      };

      print('📋 Placing order with data: $orderData');

      // ✅ USE CORRECT ENDPOINT: POST /api/Order
      await ApiService.createOrder(orderData);

      // Clear cart and reset
      clearCart();
      await loadOrders();

      Get.snackbar(
        'Success',
        'Order placed successfully!',
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
        duration: Duration(seconds: 3),
      );

      // Navigate back to home
      Get.offAllNamed('/customer-home');
    } on ApiException catch (e) {
      print('❌ API Error: ${e.message}');
      Get.snackbar('Error', 'Failed to place order: ${e.message}');
    } catch (e) {
      print('❌ Error placing order: $e');
      Get.snackbar('Error', 'Failed to place order: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ============ Helpers ============
  /// Set delivery address
  void setDeliveryAddress(String address) {
    selectedAddress.value = address;
    print('📍 Delivery address set: $address');
  }

  /// Get orders by status
  List<Order> getOrdersByStatus(String status) {
    return orders.where((order) => order.status == status).toList();
  }

  /// Get order by ID
  Order? getOrderById(String orderId) {
    try {
      return orders.firstWhere((order) => order.orderID == orderId);
    } catch (e) {
      return null;
    }
  }

  /// Get pending orders count
  int get pendingOrdersCount => getOrdersByStatus('Pending').length;

  /// Get delivered orders count
  int get deliveredOrdersCount => getOrdersByStatus('Delivered').length;

  /// Get cancelled orders count
  int get cancelledOrdersCount => getOrdersByStatus('Cancelled').length;

  /// Calculate total spent
  double get totalSpent => orders
      .where((order) => order.status == 'Delivered')
      .fold<double>(0.0, (sum, order) => sum + order.totalAmount);

  /// Search gas cylinders by name/size
  List<GasCylinder> searchCylinders(String query) {
    if (query.isEmpty) return gasCylinders;

    return gasCylinders
        .where((cylinder) =>
    cylinder.gasCompanyName.toLowerCase().contains(query.toLowerCase()) ||
        cylinder.sizeInKg.toString().contains(query) ||
        cylinder.supplierName.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  /// Filter by company
  List<GasCylinder> filterByCompany(String companyName) {
    if (companyName.isEmpty || companyName == 'All') return gasCylinders;
    return gasCylinders
        .where((cylinder) => cylinder.gasCompanyName == companyName)
        .toList();
  }

  /// Get unique companies
  List<String> get uniqueCompanies {
    final companies = gasCylinders.map((p) => p.gasCompanyName).toSet().toList();
    companies.sort();
    return companies;
  }

  /// Get unique sizes
  List<double> get uniqueSizes {
    final sizes = gasCylinders.map((p) => p.sizeInKg).toSet().toList();
    sizes.sort();
    return sizes;
  }

  /// Get cylinders by price (lowest first)
  List<GasCylinder> get cylindersByPrice {
    final sorted = [...gasCylinders];
    sorted.sort((a, b) => a.pricePerCylinder.compareTo(b.pricePerCylinder));
    return sorted;
  }

  /// Get cylinders by rating (highest first)
  List<GasCylinder> get cylindersByRating {
    final sorted = [...gasCylinders];
    sorted.sort((a, b) => b.rating.compareTo(a.rating));
    return sorted;
  }

  /// Get in-stock cylinders
  List<GasCylinder> get inStockCylinders {
    return gasCylinders.where((p) => p.quantityAvailable > 0).toList();
  }

  /// Get out-of-stock cylinders
  List<GasCylinder> get outOfStockCylinders {
    return gasCylinders.where((p) => p.quantityAvailable == 0).toList();
  }

  /// Calculate average price
  double get averagePrice {
    if (gasCylinders.isEmpty) return 0;
    final total = gasCylinders.fold<double>(
        0, (sum, product) => sum + product.pricePerCylinder);
    return total / gasCylinders.length;
  }

  /// Get total available quantity across all cylinders
  int get totalQuantityAvailable {
    return gasCylinders.fold<int>(
        0, (sum, product) => sum + product.quantityAvailable);
  }
}