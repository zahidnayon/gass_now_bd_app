class Order {
  final String orderID;
  final String customerID;
  final String supplierID;
  final DateTime orderDate;
  final double totalAmount;
  final double deliveryCharge;
  final String status;
  final List<OrderDetail> orderDetails;

  Order({
    required this.orderID,
    required this.customerID,
    required this.supplierID,
    required this.orderDate,
    required this.totalAmount,
    required this.deliveryCharge,
    required this.status,
    required this.orderDetails,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderID: json['orderID'],
      customerID: json['customerID'],
      supplierID: json['supplierID'],
      orderDate: DateTime.parse(json['orderDate']),
      totalAmount: json['totalAmount'].toDouble(),
      deliveryCharge: json['deliveryCharge'].toDouble(),
      status: json['status'],
      orderDetails: (json['orderDetails'] as List)
          .map((item) => OrderDetail.fromJson(item))
          .toList(),
    );
  }
}

class OrderDetail {
  final String orderDetailID;
  final String orderID;
  final String gasCompanyName;
  final double sizeInKg;
  final int quantity;
  final double price;

  OrderDetail({
    required this.orderDetailID,
    required this.orderID,
    required this.gasCompanyName,
    required this.sizeInKg,
    required this.quantity,
    required this.price,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    return OrderDetail(
      orderDetailID: json['orderDetailID'] ?? '',
      orderID: json['orderID'] ?? '',
      gasCompanyName: json['gasCompanyName'] ?? '',
      sizeInKg: (json['sizeInKg'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
    );
  }
}