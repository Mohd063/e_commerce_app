import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../products/models/product_model.dart';
import 'package:hive/hive.dart';

part 'wishlist_event.dart';
part 'wishlist_state.dart';

class WishlistBloc extends Bloc<WishlistEvent, WishlistState> {
  WishlistBloc() : super(WishlistInitial()) {
    on<LoadWishlist>(_onLoadWishlist);
    on<AddToWishlist>(_onAddToWishlist);
    on<RemoveFromWishlist>(_onRemoveFromWishlist);
  }

  final String boxName = 'wishlistBox';

  Future<void> _onLoadWishlist(
      LoadWishlist event, Emitter<WishlistState> emit) async {
    final box = await Hive.openBox<Product>(boxName);
    emit(WishlistLoaded(products: box.values.toList()));
  }

  Future<void> _onAddToWishlist(
      AddToWishlist event, Emitter<WishlistState> emit) async {
    final box = await Hive.openBox<Product>(boxName);

    // Create new instance to avoid HiveObject reuse issue
    final newProduct = Product(
      id: event.product.id,
      title: event.product.title,
      description: event.product.description,
      price: event.product.price,
      thumbnail: event.product.thumbnail,
    );

    await box.put(newProduct.id, newProduct);
    emit(WishlistLoaded(products: box.values.toList()));
  }

  Future<void> _onRemoveFromWishlist(
      RemoveFromWishlist event, Emitter<WishlistState> emit) async {
    final box = await Hive.openBox<Product>(boxName);
    await box.delete(event.product.id);
    emit(WishlistLoaded(products: box.values.toList()));
  }
}
