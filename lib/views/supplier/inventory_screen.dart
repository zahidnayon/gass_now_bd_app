import 'package:flutter/material.dart';
import 'package:gass_now_bd_app/controller/supplier_controller.dart';
import 'package:get/get.dart';
import '../../services/api_service.dart';

class InventoryScreen extends StatefulWidget {
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  late final SupplierController supplierController;

  @override
  void initState() {
    super.initState();
    // Initialize controller reference
    supplierController = Get.find<SupplierController>();

    // Load inventory after frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        supplierController.loadInventory();
      }
    });
  }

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
          onRefresh: () async => supplierController.loadInventory(refresh: true),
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
                        '${item.sizeInKg.toStringAsFixed(1)} KG Cylinder',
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
    final _priceController = TextEditingController();
    final _quantityController = TextEditingController();

    // Observable variables to hold fetched data
    final gasCompanies = <Map<String, dynamic>>[].obs;
    final cylinderSizes = <Map<String, dynamic>>[].obs;
    final isLoadingData = true.obs;

    String selectedCompanyID = '';
    String selectedSizeID = '';

    // Fetch data from database
    _loadGasCompaniesAndSizes(gasCompanies, cylinderSizes, isLoadingData);

    Get.dialog(
      AlertDialog(
        title: Text('Add Inventory Item'),
        content: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Gas Company Dropdown
                  Obx(() {
                    if (isLoadingData.value) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(color: Colors.orange),
                        ),
                      );
                    }

                    if (gasCompanies.isEmpty) {
                      return Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.error, color: Colors.red, size: 32),
                            SizedBox(height: 8),
                            Text(
                              'No gas companies available',
                              style: TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }

                    if (selectedCompanyID.isEmpty && gasCompanies.isNotEmpty) {
                      selectedCompanyID = gasCompanies[0]['id'] ?? '';
                    }

                    return DropdownButtonFormField<String>(
                      value: selectedCompanyID.isEmpty ? null : selectedCompanyID,
                      decoration: InputDecoration(
                        labelText: 'Gas Company',
                        border: OutlineInputBorder(),
                        helperText: 'Select from database',
                      ),
                      items: gasCompanies.map<DropdownMenuItem<String>>((company) {
                        return DropdownMenuItem<String>(
                          value: company['id'] as String,
                          child: Text(company['name'] as String),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCompanyID = value ?? '';
                          final selected = gasCompanies
                              .firstWhere((c) => c['id'] == value, orElse: () => {});
                          // No need to store company name anymore
                        });
                      },
                    );
                  }),
                  SizedBox(height: 16),

                  // Cylinder Size Dropdown
                  Obx(() {
                    if (isLoadingData.value) {
                      return SizedBox.shrink();
                    }

                    if (cylinderSizes.isEmpty) {
                      return Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.error, color: Colors.red, size: 32),
                            SizedBox(height: 8),
                            Text(
                              'No cylinder sizes available',
                              style: TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }

                    if (selectedSizeID.isEmpty && cylinderSizes.isNotEmpty) {
                      selectedSizeID = cylinderSizes[0]['id'] ?? '';
                    }

                    return DropdownButtonFormField<String>(
                      value: selectedSizeID.isEmpty ? null : selectedSizeID,
                      decoration: InputDecoration(
                        labelText: 'Cylinder Size (KG)',
                        border: OutlineInputBorder(),
                        helperText: 'Select from database',
                      ),
                      items: cylinderSizes.map<DropdownMenuItem<String>>((size) {
                        return DropdownMenuItem<String>(
                          value: size['id'] as String,
                          child: Text('${size['size']} KG'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedSizeID = value ?? '';
                        });
                      },
                    );
                  }),
                  SizedBox(height: 16),

                  // Price Input
                  TextField(
                    controller: _priceController,
                    decoration: InputDecoration(
                      labelText: 'Price per Cylinder',
                      border: OutlineInputBorder(),
                      hintText: 'e.g., 1200.00',
                      prefixText: '৳',
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                  ),
                  SizedBox(height: 16),

                  // Quantity Input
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
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (selectedCompanyID.isEmpty) {
                Get.snackbar('Error', 'Please select a gas company');
                return;
              }
              if (selectedSizeID.isEmpty) {
                Get.snackbar('Error', 'Please select cylinder size');
                return;
              }
              if (_priceController.text.isEmpty || _quantityController.text.isEmpty) {
                Get.snackbar('Error', 'Please fill all fields');
                return;
              }

              try {
                final itemData = {
                  'gasCompanyID': selectedCompanyID,
                  'cylinderSizeID': selectedSizeID,
                  'pricePerCylinder': double.parse(_priceController.text),
                  'quantityAvailable': int.parse(_quantityController.text),
                };

                print('📦 Inventory data to send: $itemData');
                supplierController.addInventoryItem(itemData);
                Get.back();
              } catch (e) {
                print('❌ Error in addInventoryItem: $e');
                Get.snackbar('Error', 'Please enter valid numbers: $e');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text('Add Item', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// Fetch gas companies and cylinder sizes from the database
  void _loadGasCompaniesAndSizes(
      RxList<Map<String, dynamic>> gasCompanies,
      RxList<Map<String, dynamic>> cylinderSizes,
      RxBool isLoadingData,
      ) async {
    try {
      print('📦 Loading gas companies and cylinder sizes...');

      // Fetch Gas Companies
      final companiesResponse = await ApiService.getGasCompanies();
      final companies = companiesResponse
          .map((item) {
        if (item is Map<String, dynamic>) {
          return {
            'id': item['gasCompanyID'] ?? item['id'] ?? '',
            'name': item['companyName'] ?? item['name'] ?? '',
          };
        }
        return {'id': '', 'name': item.toString()};
      })
          .where((company) => (company['name'] as String).isNotEmpty)
          .toList();

      gasCompanies.value = companies;
      print('✅ Loaded ${companies.length} gas companies');

      // Fetch Cylinder Sizes
      final sizesResponse = await ApiService.getCylinderSizes();
      final sizes = sizesResponse
          .map((item) {
        if (item is Map<String, dynamic>) {
          return {
            'id': item['cylinderSizeID'] ?? item['id'] ?? '',
            'size': item['sizeInKg'] ?? item['size'] ?? 0.0,
          };
        }
        return {'id': '', 'size': 0.0};
      })
          .where((size) => (size['id'] as String).isNotEmpty)
          .toList();

      cylinderSizes.value = sizes;
      print('✅ Loaded ${sizes.length} cylinder sizes');

      isLoadingData.value = false;
    } catch (e) {
      print('❌ Error loading data: $e');
      isLoadingData.value = false;

      Get.snackbar(
        'Error Loading Data',
        'Could not load gas companies or sizes',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
        duration: Duration(seconds: 5),
      );
    }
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
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.gasCompanyName,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    '${item.sizeInKg.toStringAsFixed(1)} KG Cylinder',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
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
                helperText: 'Current: ${item.quantityAvailable} cylinders',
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
              if (_quantityController.text.isEmpty) {
                Get.snackbar('Error', 'Please enter quantity');
                return;
              }

              try {
                final newQuantity = int.parse(_quantityController.text);
                if (newQuantity >= 0) {
                  supplierController.updateInventoryQuantity(
                    item.supplierInventoryID,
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
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.gasCompanyName,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    '${item.sizeInKg.toStringAsFixed(1)} KG Cylinder',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                  Text(
                    'Current: ৳${item.pricePerCylinder.toStringAsFixed(2)}',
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
              if (_priceController.text.isEmpty) {
                Get.snackbar('Error', 'Please enter price');
                return;
              }

              try {
                final newPrice = double.parse(_priceController.text);
                if (newPrice > 0) {
                  supplierController.updateInventoryPrice(
                    item.supplierInventoryID,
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
            child: Text('Update Price', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}