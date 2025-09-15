import 'package:e_commerce_app/features/cart/model/cart_model.dart';
import 'package:equatable/equatable.dart';

abstract class CartState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final List<CartItem> items;
  CartLoaded({required this.items});

  @override
  List<Object?> get props => [items];
}
