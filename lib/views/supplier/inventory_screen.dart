import 'package:flutter/material.dart';
import 'package:gass_now_bd_app/controller/supplier_controller.dart';
import 'package:get/get.dart';

class InventoryScreen extends StatelessWidget {
  final SupplierController supplierController = Get.find<SupplierController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Inventory Management'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => _showAddInventoryDialog(),
          ),
        ],
      ),
      body: Obx(() {
        if (supplierController.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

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
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _showAddInventoryDialog(),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  child: Text('Add First Item',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => supplierController.loadInventory(),
          child: ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: supplierController.inventory.length,
            itemBuilder: (context, index) {
              final item = supplierController.inventory[index];
              return _buildInventoryCard(item);
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddInventoryDialog(),
        backgroundColor: Colors.orange,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildInventoryCard(item) {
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
                        item.gasCompanyName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${item.sizeInKg} KG Cylinder',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '৳${item.pricePerCylinder.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    Text(
                      'per cylinder',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Available Stock',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      '${item.quantityAvailable} cylinders',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: item.quantityAvailable > 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    // Edit Price Button
                    ElevatedButton.icon(
                      onPressed: () => _showEditPriceDialog(item),
                      icon: Icon(Icons.attach_money, size: 16),
                      label: Text('Price'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      ),
                    ),
                    SizedBox(width: 8),
                    // Update Stock Button
                    ElevatedButton.icon(
                      onPressed: () => _showUpdateStockDialog(item),
                      icon: Icon(Icons.edit, size: 16),
                      label: Text('Stock'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: 12),

            // Stock Status Indicator
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: item.quantityAvailable > 10
                    ? Colors.green.withOpacity(0.1)
                    : item.quantityAvailable > 0
                    ? Colors.orange.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: item.quantityAvailable > 10
                      ? Colors.green.withOpacity(0.3)
                      : item.quantityAvailable > 0
                      ? Colors.orange.withOpacity(0.3)
                      : Colors.red.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    item.quantityAvailable > 10
                        ? Icons.check_circle
                        : item.quantityAvailable > 0
                        ? Icons.warning
                        : Icons.error,
                    size: 16,
                    color: item.quantityAvailable > 10
                        ? Colors.green
                        : item.quantityAvailable > 0
                        ? Colors.orange
                        : Colors.red,
                  ),
                  SizedBox(width: 8),
                  Text(
                    item.quantityAvailable > 10
                        ? 'In Stock'
                        : item.quantityAvailable > 0
                        ? 'Low Stock'
                        : 'Out of Stock',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: item.quantityAvailable > 10
                          ? Colors.green
                          : item.quantityAvailable > 0
                          ? Colors.orange
                          : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddInventoryDialog() {
    final _companyController = TextEditingController();
    final _sizeController = TextEditingController();
    final _priceController = TextEditingController();
    final _quantityController = TextEditingController();

    // Pre-populate with common gas companies for Bangladesh
    final List<String> gasCompanies = [
      'Bashundhara LP Gas',
      'Beximco LP Gas',
      'Omera Petroleum',
      'Jamuna Oil Company',
      'Total Gas',
      'Rupantarita Prakritik Gas',
      'Other'
    ];

    String selectedCompany = gasCompanies[0];

    Get.dialog(
      AlertDialog(
        title: Text('Add Inventory Item'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Gas Company Dropdown
              DropdownButtonFormField<String>(
                value: selectedCompany,
                decoration: InputDecoration(
                  labelText: 'Gas Company',
                  border: OutlineInputBorder(),
                ),
                items: gasCompanies.map((company) {
                  return DropdownMenuItem(
                    value: company,
                    child: Text(company),
                  );
                }).toList(),
                onChanged: (value) {
                  selectedCompany = value!;
                  if (value == 'Other') {
                    // Show text field for custom company name
                  }
                },
              ),

              if (selectedCompany == 'Other') ...[
                SizedBox(height: 16),
                TextField(
                  controller: _companyController,
                  decoration: InputDecoration(
                    labelText: 'Custom Gas Company Name',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],

              SizedBox(height: 16),

              // Cylinder Size Dropdown
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Cylinder Size (KG)',
                  border: OutlineInputBorder(),
                ),
                items: ['12.5', '14.2', '19', '35', '45'].map((size) {
                  return DropdownMenuItem(
                    value: size,
                    child: Text('$size KG'),
                  );
                }).toList(),
                onChanged: (value) {
                  _sizeController.text = value!;
                },
              ),

              SizedBox(height: 16),
              TextField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: 'Price per Cylinder',
                  border: OutlineInputBorder(),
                  prefixText: '৳', // Fixed the unterminated string
                  hintText: 'e.g., 1200.00',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              SizedBox(height: 16),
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
          ElevatedButton(
            onPressed: () {
              String companyName = selectedCompany == 'Other'
                  ? _companyController.text
                  : selectedCompany;

              if (companyName.isNotEmpty &&
                  _sizeController.text.isNotEmpty &&
                  _priceController.text.isNotEmpty &&
                  _quantityController.text.isNotEmpty) {

                try {
                  final itemData = {
                    'gasCompanyName': companyName,
                    'sizeInKg': double.parse(_sizeController.text),
                    'pricePerCylinder': double.parse(_priceController.text),
                    'quantityAvailable': int.parse(_quantityController.text),
                  };

                  supplierController.addInventoryItem(itemData);
                  Get.back();

                  Get.snackbar(
                    'Success',
                    'Inventory item added successfully!',
                    backgroundColor: Colors.green.shade100,
                    colorText: Colors.green.shade800,
                  );
                } catch (e) {
                  Get.snackbar('Error', 'Please enter valid numbers');
                }
              } else {
                Get.snackbar('Error', 'Please fill all fields');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text('Add Item', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showUpdateStockDialog(item) {
    final _quantityController = TextEditingController(
      text: item.quantityAvailable.toString(),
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
                    item.gasCompanyName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${item.sizeInKg} KG Cylinder',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    'Current Price: ৳${item.pricePerCylinder.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Colors.orange.shade700,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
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
                helperText: 'Current stock: ${item.quantityAvailable} cylinders',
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
          ElevatedButton(
            onPressed: () {
              if (_quantityController.text.isNotEmpty) {
                try {
                  final newQuantity = int.parse(_quantityController.text);
                  if (newQuantity >= 0) {
                    supplierController.updateInventoryQuantity(
                      item.supplierInventoryID,
                      newQuantity,
                    );
                    Get.back();

                    Get.snackbar(
                      'Stock Updated',
                      'Stock quantity updated to $newQuantity cylinders',
                      backgroundColor: Colors.blue.shade100,
                      colorText: Colors.blue.shade800,
                    );
                  } else {
                    Get.snackbar('Error', 'Quantity cannot be negative');
                  }
                } catch (e) {
                  Get.snackbar('Error', 'Please enter a valid number');
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditPriceDialog(item) {
    final _priceController = TextEditingController(
      text: item.pricePerCylinder.toStringAsFixed(2),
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
                    item.gasCompanyName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${item.sizeInKg} KG Cylinder',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    'Current Price: ৳${item.pricePerCylinder.toStringAsFixed(2)}',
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
          ElevatedButton(
            onPressed: () {
              if (_priceController.text.isNotEmpty) {
                try {
                  final newPrice = double.parse(_priceController.text);
                  if (newPrice > 0) {
                    supplierController.updateInventoryPrice(
                      item.supplierInventoryID,
                      newPrice,
                    );
                    Get.back();

                    Get.snackbar(
                      'Price Updated',
                      'Price updated to ৳${newPrice.toStringAsFixed(2)}',
                      backgroundColor: Colors.green.shade100,
                      colorText: Colors.green.shade800,
                    );
                  } else {
                    Get.snackbar('Error', 'Price must be greater than 0');
                  }
                } catch (e) {
                  Get.snackbar('Error', 'Please enter a valid price');
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text('Update Price', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}