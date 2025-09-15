import 'package:bloc/bloc.dart';
import 'package:e_commerce_app/features/cart/model/cart_model.dart';
import 'package:hive/hive.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final Box<CartItem> cartBox;

  CartBloc({required this.cartBox}) : super(CartLoading()) {
    on<LoadCart>(_onLoadCart);
    on<AddToCart>(_onAddToCart);
    on<RemoveFromCart>(_onRemoveFromCart);
    on<IncreaseQuantity>(_onIncreaseQuantity);
    on<DecreaseQuantity>(_onDecreaseQuantity);
  }

  void _onLoadCart(LoadCart event, Emitter<CartState> emit) {
    emit(CartLoaded(items: List<CartItem>.from(cartBox.values)));
  }

  void _onAddToCart(AddToCart event, Emitter<CartState> emit) async {
    final index = cartBox.values.toList().indexWhere(
          (item) => item.product.id == event.item.product.id,
        );

    if (index >= 0) {
      final existingItem = cartBox.getAt(index)!;
      existingItem.quantity += event.item.quantity;
      await existingItem.save();
    } else {
      await cartBox.add(event.item);
    }

    emit(CartLoaded(items: List<CartItem>.from(cartBox.values)));
  }

  void _onRemoveFromCart(RemoveFromCart event, Emitter<CartState> emit) async {
    final index = cartBox.values.toList().indexWhere(
          (item) => item.key == event.item.key,
        );
    if (index >= 0) {
      await cartBox.deleteAt(index);
    }
    emit(CartLoaded(items: List<CartItem>.from(cartBox.values)));
  }
void _onIncreaseQuantity(IncreaseQuantity event, Emitter<CartState> emit) async {
  // Hive me correct item dhundo by product id
  final index = cartBox.values.toList().indexWhere(
    (item) => item.product.id == event.item.product.id,
  );

  if (index >= 0) {
    final hiveItem = cartBox.getAt(index)!;
    hiveItem.quantity += 1;
    await hiveItem.save();

    final updatedItems = cartBox.values
        .map((item) => CartItem(product: item.product, quantity: item.quantity))
        .toList();
    emit(CartLoaded(items: updatedItems));
  }
}

void _onDecreaseQuantity(DecreaseQuantity event, Emitter<CartState> emit) async {
  final index = cartBox.values.toList().indexWhere(
    (item) => item.product.id == event.item.product.id,
  );

  if (index >= 0) {
    final hiveItem = cartBox.getAt(index)!;
    if (hiveItem.quantity > 1) {
      hiveItem.quantity -= 1;
      await hiveItem.save();

      final updatedItems = cartBox.values
          .map((item) => CartItem(product: item.product, quantity: item.quantity))
          .toList();
      emit(CartLoaded(items: updatedItems));
    }
  }
}

}
