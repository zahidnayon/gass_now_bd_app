class GasCylinder {
  final String supplierInventoryID;
  final String supplierID;
  final String gasCompanyName;
  final double sizeInKg;
  final int quantityAvailable;
  final double pricePerCylinder;
  final String supplierName;
  final double rating;

  GasCylinder({
    required this.supplierInventoryID,
    required this.supplierID,
    required this.gasCompanyName,
    required this.sizeInKg,
    required this.quantityAvailable,
    required this.pricePerCylinder,
    required this.supplierName,
    required this.rating,
  });

  factory GasCylinder.fromJson(Map<String, dynamic> json) {
    // Handle both API field names: 'sizeInKg' and 'cylinderSizeKg'
    final sizeValue = json['sizeInKg'] ?? json['cylinderSizeKg'];
    final gasCompanyValue = json['gasCompanyName'] ?? 'Unknown';
    final supplierNameValue = json['supplierName'] ?? 'Unknown Supplier';

    return GasCylinder(
      supplierInventoryID: json['supplierInventoryID'] ?? '',
      supplierID: json['supplierID'] ?? '',
      gasCompanyName: gasCompanyValue.toString(),
      sizeInKg: sizeValue != null ? (sizeValue is double ? sizeValue : double.tryParse(sizeValue.toString()) ?? 0.0) : 0.0,
      quantityAvailable: json['quantityAvailable'] ?? 0,
      pricePerCylinder: json['pricePerCylinder'] != null
          ? (json['pricePerCylinder'] is double
          ? json['pricePerCylinder']
          : double.tryParse(json['pricePerCylinder'].toString()) ?? 0.0)
          : 0.0,
      supplierName: supplierNameValue.toString(),
      rating: json['rating'] != null
          ? (json['rating'] is double
          ? json['rating']
          : double.tryParse(json['rating'].toString()) ?? 0.0)
          : 0.0,
    );
  }
}