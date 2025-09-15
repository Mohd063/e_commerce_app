import 'package:hive/hive.dart';
import '../../products/models/product_model.dart';

part 'cart_item_model.g.dart';

@HiveType(typeId: 1)
class CartItem extends HiveObject {
  @HiveField(0)
  final Product product;

  @HiveField(1)
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  // ✅ copyWith method for Bloc state updates
  CartItem copyWith({Product? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }
}
