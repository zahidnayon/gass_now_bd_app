import 'package:gass_now_bd_app/models/gas_cylinder_model.dart';

class CartItem {
  final GasCylinder gasCylinder;
  int quantity;

  CartItem({
    required this.gasCylinder,
    required this.quantity,
  });

  double get totalPrice => gasCylinder.pricePerCylinder * quantity;
}
