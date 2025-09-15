import 'package:e_commerce_app/features/cart/model/cart_model.dart';
import 'package:e_commerce_app/features/products/models/product_model.dart';
import 'package:equatable/equatable.dart';

abstract class CartEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadCart extends CartEvent {}

class AddToCart extends CartEvent {
  final CartItem item;

  AddToCart({required this.item});

  @override
  List<Object?> get props => [item];
}


class RemoveFromCart extends CartEvent {
  final CartItem item;
  RemoveFromCart({required this.item});

  @override
  List<Object?> get props => [item];
}

class IncreaseQuantity extends CartEvent {
  final CartItem item;
  IncreaseQuantity({required this.item});

  @override
  List<Object?> get props => [item];
}

class DecreaseQuantity extends CartEvent {
  final CartItem item;
  DecreaseQuantity({required this.item});

  @override
  List<Object?> get props => [item];
}
