// controllers/customer_controller.dart
import 'package:get/get.dart';
import '../models/gas_cylinder_model.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

class CustomerController extends GetxController {
  var isLoading = false.obs;
  var gasCylinders = <GasCylinder>[].obs;
  var cartItems = <CartItem>[].obs;
  var orders = <Order>[].obs;
  var selectedAddress = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadGasCylinders();
    loadOrders();
  }

  void loadGasCylinders() async {
    try {
      isLoading.value = true;
      final response = await ApiService.getProducts();

      // Transform response to GasCylinder objects
      gasCylinders.value = response
          .map((item) => GasCylinder.fromJson(item))
          .toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load gas cylinders: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void addToCart(GasCylinder gasCylinder, int quantity) {
    final existingIndex = cartItems.indexWhere(
            (item) => item.gasCylinder.supplierInventoryID == gasCylinder.supplierInventoryID);

    if (existingIndex >= 0) {
      cartItems[existingIndex].quantity += quantity;
    } else {
      cartItems.add(CartItem(gasCylinder: gasCylinder, quantity: quantity));
    }

    Get.snackbar('Success', 'Added to cart!');
  }

  void removeFromCart(int index) {
    cartItems.removeAt(index);
  }

  void updateCartQuantity(int index, int quantity) {
    if (quantity > 0) {
      cartItems[index].quantity = quantity;
    }
  }

  double get cartTotal {
    return cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  Future<void> placeOrder() async {
    if (cartItems.isEmpty) {
      Get.snackbar('Error', 'Cart is empty');
      return;
    }
    if (selectedAddress.value.isEmpty) {
      Get.snackbar('Error', 'Please select a delivery address.');
      return;
    }

    try {
      isLoading.value = true;

      final orderData = {
        'items': cartItems.map((item) => {
          'supplierInventoryID': item.gasCylinder.supplierInventoryID,
          'quantity': item.quantity,
          'price': item.gasCylinder.pricePerCylinder,
        }).toList(),
        'totalAmount': cartTotal,
        'deliveryAddress': selectedAddress.value,
      };

      await ApiService.createOrder(orderData);

      // Clear cart
      cartItems.clear();

      // Reload orders
      loadOrders();

      Get.snackbar('Success', 'Order placed successfully!');
      Get.back(); // Go back from cart screen
    } catch (e) {
      Get.snackbar('Error', 'Failed to place order: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void loadOrders() async {
    try {
      isLoading.value = true;
      final response = await ApiService.getOrders();
      orders.value = response.map((item) => Order.fromJson(item)).toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load orders: $e');
    } finally {
      isLoading.value = false;
    }
  }
}