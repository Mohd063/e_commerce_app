part of 'product_bloc.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

class FetchProducts extends ProductEvent {
  final String? query;
  final String? category;
  final bool reset;

  const FetchProducts({this.query, this.category, this.reset = false});
}

// ✅ New event for related products
class FetchRelatedProducts extends ProductEvent {
  final String category;
  const FetchRelatedProducts({required this.category});

  @override
  List<Object?> get props => [category];
}
