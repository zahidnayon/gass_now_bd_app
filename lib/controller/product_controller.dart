import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gas_cylinder_model.dart';
import '../services/api_service.dart';

class ProductController extends GetxController {
  // Observable state - READ ONLY for customers
  var isLoading = false.obs;
  var products = <GasCylinder>[].obs;
  var categories = <String>[].obs;
  var selectedCategory = ''.obs;

  @override
  void onInit() {
    super.onInit();
    print('🛒 ProductController initialized');
  }

  @override
  void onClose() {
    super.onClose();
    print('🛒 ProductController closed');
  }

  // ============ Product Loading (Customer View - READ ONLY) ============
  /// Load all products from GET /api/Product
  /// This is for CUSTOMERS to browse available products
  /// SUPPLIERS should use SupplierController for inventory management
  Future<void> loadProducts({bool refresh = false}) async {
    try {
      if (refresh) products.clear();

      isLoading.value = true;
      print('🛒 Loading all products (customer view)');

      // ✅ USE CORRECT ENDPOINT: GET /api/Product
      final response = await ApiService.getProducts();

      final items = response
          .map((item) => GasCylinder.fromJson(item))
          .toList();

      products.value = items;
      print('✅ Loaded ${products.length} products');

      if (refresh && items.isNotEmpty) {
        Get.snackbar(
          'Success',
          'Loaded ${products.length} products',
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade800,
          duration: Duration(seconds: 2),
        );
      }
    } on ApiException catch (e) {
      print('❌ Error loading products: ${e.message}');
      Get.snackbar('Error', 'Failed to load products: ${e.message}');
    } catch (e) {
      print('❌ Error loading products: $e');
      Get.snackbar('Error', 'Failed to load products: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ============ Category Management ============
  /// Load categories from API
  Future<void> loadCategories() async {
    try {
      print('📂 Loading categories');
      final response = await ApiService.getCategories();

      final categoryNames = response
          .map((category) {
        if (category is Map<String, dynamic>) {
          return category['name'] ??
              category['categoryName'] ??
              category['title'] ??
              '';
        }
        return category.toString();
      })
          .where((name) => name.isNotEmpty)
          .toList();

      categories.value = categoryNames.cast<String>();
      print('✅ Loaded ${categories.length} categories');
    } on ApiException catch (e) {
      print('⚠️ Error loading categories: ${e.message}');
      // Fallback to default categories
      categories.value = ['All', 'Gas', 'Accessories'];
    } catch (e) {
      print('⚠️ Error: $e');
      categories.value = ['All', 'Gas', 'Accessories'];
    }
  }

  // ============ Search & Filter ============
  /// Search products by name or size
  List<GasCylinder> searchProducts(String query) {
    if (query.isEmpty) return products;

    return products
        .where((product) =>
    product.gasCompanyName.toLowerCase().contains(query.toLowerCase()) ||
        product.sizeInKg.toString().contains(query) ||
        product.supplierName.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  /// Filter products by company name
  List<GasCylinder> filterByCompany(String companyName) {
    if (companyName.isEmpty || companyName == 'All') return products;
    return products
        .where((product) => product.gasCompanyName == companyName)
        .toList();
  }

  /// Filter products by category
  List<GasCylinder> filterByCategory(String categoryName) {
    if (categoryName.isEmpty || categoryName == 'All') return products;
    return products.toList();
  }

  /// Get unique gas companies
  List<String> get uniqueCompanies {
    final companies = products.map((p) => p.gasCompanyName).toSet().toList();
    companies.sort();
    return companies;
  }

  /// Get unique cylinder sizes
  List<double> get uniqueSizes {
    final sizes = products.map((p) => p.sizeInKg).toSet().toList();
    sizes.sort();
    return sizes;
  }

  /// Get products sorted by price (lowest first)
  List<GasCylinder> get productsByPrice {
    final sorted = [...products];
    sorted.sort((a, b) => a.pricePerCylinder.compareTo(b.pricePerCylinder));
    return sorted;
  }

  /// Get products sorted by rating (highest first)
  List<GasCylinder> get productsByRating {
    final sorted = [...products];
    sorted.sort((a, b) => b.rating.compareTo(a.rating));
    return sorted;
  }

  /// Get in-stock products only
  List<GasCylinder> get inStockProducts {
    return products.where((p) => p.quantityAvailable > 0).toList();
  }

  /// Get out-of-stock products only
  List<GasCylinder> get outOfStockProducts {
    return products.where((p) => p.quantityAvailable == 0).toList();
  }

  /// Calculate average price across all products
  double get averagePrice {
    if (products.isEmpty) return 0;
    final total = products.fold<double>(0, (sum, product) => sum + product.pricePerCylinder);
    return total / products.length;
  }

  /// Get total quantity available across all products
  int get totalQuantityAvailable {
    return products.fold<int>(0, (sum, product) => sum + product.quantityAvailable);
  }

  /// Get product by ID
  GasCylinder? getProductById(String productId) {
    try {
      return products.firstWhere(
            (product) => product.supplierInventoryID == productId,
      );
    } catch (e) {
      return null;
    }
  }

  /// Get products by supplier
  List<GasCylinder> getProductsBySupplier(String supplierName) {
    return products
        .where((product) => product.supplierName == supplierName)
        .toList();
  }

  /// Get products within price range
  List<GasCylinder> getProductsByPriceRange(double minPrice, double maxPrice) {
    return products
        .where((product) =>
    product.pricePerCylinder >= minPrice &&
        product.pricePerCylinder <= maxPrice)
        .toList();
  }

  /// Get products with minimum rating
  List<GasCylinder> getProductsByMinRating(double minRating) {
    return products.where((product) => product.rating >= minRating).toList();
  }

  /// Get best rated products
  List<GasCylinder> get bestRatedProducts {
    if (products.isEmpty) return [];
    final maxRating = products.map((p) => p.rating).reduce((a, b) => a > b ? a : b);
    return products.where((p) => p.rating == maxRating).toList();
  }

  /// Get cheapest products
  List<GasCylinder> get cheapestProducts {
    if (products.isEmpty) return [];
    final minPrice = products
        .map((p) => p.pricePerCylinder)
        .reduce((a, b) => a < b ? a : b);
    return products.where((p) => p.pricePerCylinder == minPrice).toList();
  }

  /// Get most expensive products
  List<GasCylinder> get mostExpensiveProducts {
    if (products.isEmpty) return [];
    final maxPrice = products
        .map((p) => p.pricePerCylinder)
        .reduce((a, b) => a > b ? a : b);
    return products.where((p) => p.pricePerCylinder == maxPrice).toList();
  }

  /// Search by company name (case-insensitive)
  List<String> searchCompanies(String query) {
    if (query.isEmpty) return uniqueCompanies;
    return uniqueCompanies
        .where((company) => company.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  /// Get products with specific size
  List<GasCylinder> getProductsBySize(double sizeInKg) {
    return products.where((product) => product.sizeInKg == sizeInKg).toList();
  }

  /// Count products in stock
  int get inStockCount => inStockProducts.length;

  /// Count products out of stock
  int get outOfStockCount => outOfStockProducts.length;

  /// Check if a product is available
  bool isProductAvailable(String productId) {
    final product = getProductById(productId);
    return product != null && product.quantityAvailable > 0;
  }

  /// Get availability status string
  String getAvailabilityStatus(String productId) {
    final product = getProductById(productId);
    if (product == null) return 'Not found';
    if (product.quantityAvailable == 0) return 'Out of Stock';
    if (product.quantityAvailable <= 5) return 'Low Stock';
    return 'In Stock';
  }

  /// Get color for availability status
  Color getAvailabilityColor(String productId) {
    final product = getProductById(productId);
    if (product == null) return Colors.grey;
    if (product.quantityAvailable == 0) return Colors.red;
    if (product.quantityAvailable <= 5) return Colors.orange;
    return Colors.green;
  }
}