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
    return GasCylinder(
      supplierInventoryID: json['supplierInventoryID'],
      supplierID: json['supplierID'],
      gasCompanyName: json['gasCompanyName'],
      sizeInKg: json['sizeInKg'].toDouble(),
      quantityAvailable: json['quantityAvailable'],
      pricePerCylinder: json['pricePerCylinder'].toDouble(),
      supplierName: json['supplierName'],
      rating: json['rating']?.toDouble() ?? 0.0,
    );
  }
}