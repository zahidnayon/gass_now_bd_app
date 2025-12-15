import 'package:flutter/material.dart';
import 'package:gass_now_bd_app/controller/supplier_controller.dart';
import 'package:get/get.dart';

class ProductsListScreen extends StatefulWidget {
  @override
  _ProductsListScreenState createState() => _ProductsListScreenState();
}

class _ProductsListScreenState extends State<ProductsListScreen> {
  // ✅ CHANGED: Use SupplierController instead of ProductController
  // This is for SUPPLIER inventory management, not customer product browsing
  final SupplierController supplierController = Get.find<SupplierController>();

  @override
  void initState() {
    super.initState();
    // Load supplier's inventory
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        supplierController.loadInventory(refresh: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Inventory Management'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => _showAddProductDialog(),
          ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => supplierController.loadInventory(refresh: true),
          ),
        ],
      ),
      body: Obx(() {
        // Loading state
        if (supplierController.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.orange),
                SizedBox(height: 16),
                Text('Loading inventory...'),
              ],
            ),
          );
        }

        // Empty state
        if (supplierController.inventory.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'No inventory items',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _showAddProductDialog(),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  child: Text('Add First Item',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        }

        // Products/Inventory list
        return RefreshIndicator(
          onRefresh: () async =>
              supplierController.loadInventory(refresh: true),
          child: ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: supplierController.inventory.length,
            itemBuilder: (context, index) {
              final product = supplierController.inventory[index];
              return _buildProductCard(product);
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProductDialog(),
        backgroundColor: Colors.orange,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildProductCard(dynamic product) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.local_gas_station,
                    size: 30,
                    color: Colors.orange,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.gasCompanyName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${product.sizeInKg} KG - ৳${product.pricePerCylinder.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        'by ${product.supplierName}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Available',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      '${product.quantityAvailable} units',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: product.quantityAvailable > 0
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showEditPriceDialog(product),
                      icon: Icon(Icons.attach_money, size: 16),
                      label: Text('Price'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      ),
                    ),
                    SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _showEditStockDialog(product),
                      icon: Icon(Icons.edit, size: 16),
                      label: Text('Stock'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      ),
                    ),
                    SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _showDeleteConfirmDialog(product),
                      icon: Icon(Icons.delete, size: 16),
                      label: Text('Delete'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddProductDialog() {
    final _companyController = TextEditingController();
    final _sizeController = TextEditingController();
    final _priceController = TextEditingController();
    final _quantityController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: Text('Add Inventory Item'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Gas Company
              TextField(
                controller: _companyController,
                decoration: InputDecoration(
                  labelText: 'Gas Company Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business),
                  hintText: 'e.g., Linde Gas',
                ),
              ),
              SizedBox(height: 16),

              // Cylinder Size
              TextField(
                controller: _sizeController,
                decoration: InputDecoration(
                  labelText: 'Cylinder Size (KG)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.scale),
                  hintText: 'e.g., 12, 30, 50',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              SizedBox(height: 16),

              // Price
              TextField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: 'Price per Cylinder',
                  border: OutlineInputBorder(),
                  prefixText: '৳',
                  hintText: 'e.g., 1200.00',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              SizedBox(height: 16),

              // Quantity
              TextField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText: 'Initial Quantity',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., 50',
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          Obx(() => ElevatedButton(
            onPressed: supplierController.isLoading.value
                ? null
                : () {
              if (_companyController.text.isEmpty) {
                Get.snackbar('Error', 'Please enter gas company name');
                return;
              }
              if (_sizeController.text.isEmpty) {
                Get.snackbar('Error', 'Please enter cylinder size');
                return;
              }
              if (_priceController.text.isEmpty ||
                  _quantityController.text.isEmpty) {
                Get.snackbar('Error', 'Please fill all fields');
                return;
              }

              try {
                final itemData = {
                  'gasCompanyName': _companyController.text,
                  'sizeInKg': double.parse(_sizeController.text),
                  'pricePerCylinder': double.parse(_priceController.text),
                  'quantityAvailable': int.parse(_quantityController.text),
                };

                print('📦 Adding inventory item: $itemData');
                // ✅ CHANGED: Use SupplierController method
                supplierController.addInventoryItem(itemData);
                Get.back();
              } catch (e) {
                print('❌ Error: $e');
                Get.snackbar('Error', 'Please enter valid data: $e');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: supplierController.isLoading.value
                ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : Text('Add Item', style: TextStyle(color: Colors.white)),
          )),
        ],
      ),
    );
  }

  void _showEditStockDialog(dynamic product) {
    final _quantityController = TextEditingController(
      text: product.quantityAvailable.toString(),
    );

    Get.dialog(
      AlertDialog(
        title: Text('Update Stock'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.gasCompanyName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${product.sizeInKg.toStringAsFixed(1)} KG Cylinder',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _quantityController,
              decoration: InputDecoration(
                labelText: 'Available Quantity',
                border: OutlineInputBorder(),
                hintText: 'Enter new stock quantity',
                helperText: 'Current stock: ${product.quantityAvailable} cylinders',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          Obx(() => ElevatedButton(
            onPressed: supplierController.isLoading.value
                ? null
                : () {
              if (_quantityController.text.isEmpty) {
                Get.snackbar('Error', 'Please enter quantity');
                return;
              }

              try {
                final newQuantity = int.parse(_quantityController.text);
                if (newQuantity >= 0) {
                  print('📦 Updating stock - ID: ${product.supplierInventoryID}, Quantity: $newQuantity');
                  // ✅ CHANGED: Use SupplierController method
                  supplierController.updateInventoryQuantity(
                    product.supplierInventoryID,
                    newQuantity,
                  );
                  Get.back();
                } else {
                  Get.snackbar('Error', 'Quantity cannot be negative');
                }
              } catch (e) {
                Get.snackbar('Error', 'Please enter a valid number');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: supplierController.isLoading.value
                ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : Text('Update', style: TextStyle(color: Colors.white)),
          )),
        ],
      ),
    );
  }

  void _showEditPriceDialog(dynamic product) {
    final _priceController = TextEditingController(
      text: product.pricePerCylinder.toStringAsFixed(2),
    );

    Get.dialog(
      AlertDialog(
        title: Text('Update Price'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.gasCompanyName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${product.sizeInKg.toStringAsFixed(1)} KG Cylinder',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    'Current Price: ৳${product.pricePerCylinder.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _priceController,
              decoration: InputDecoration(
                labelText: 'New Price per Cylinder',
                border: OutlineInputBorder(),
                prefixText: '৳',
                hintText: 'Enter new price',
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          Obx(() => ElevatedButton(
            onPressed: supplierController.isLoading.value
                ? null
                : () {
              if (_priceController.text.isEmpty) {
                Get.snackbar('Error', 'Please enter price');
                return;
              }

              try {
                final newPrice = double.parse(_priceController.text);
                if (newPrice > 0) {
                  print('📦 Updating price - ID: ${product.supplierInventoryID}, Price: $newPrice');
                  // ✅ CHANGED: Use SupplierController method
                  supplierController.updateInventoryPrice(
                    product.supplierInventoryID,
                    newPrice,
                  );
                  Get.back();
                } else {
                  Get.snackbar('Error', 'Price must be greater than 0');
                }
              } catch (e) {
                Get.snackbar('Error', 'Please enter a valid price');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: supplierController.isLoading.value
                ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : Text('Update Price', style: TextStyle(color: Colors.white)),
          )),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(dynamic product) {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.delete, color: Colors.red),
            SizedBox(width: 12),
            Text('Delete Item'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to delete this inventory item?'),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.gasCompanyName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${product.sizeInKg} KG - ৳${product.pricePerCylinder.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12),
            Text(
              'This action cannot be undone.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.red,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          Obx(() => ElevatedButton(
            onPressed: supplierController.isLoading.value
                ? null
                : () {
              print('📦 Deleting item: ${product.supplierInventoryID}');
              // ✅ CHANGED: Use SupplierController method
              supplierController.deleteInventoryItem(
                product.supplierInventoryID,
              );
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: supplierController.isLoading.value
                ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : Text('Delete'),
          )),
        ],
      ),
    );
  }
}