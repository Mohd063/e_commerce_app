import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:e_commerce_app/core/api/api_client.dart';
import '../models/product_model.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ApiClient apiClient;
  int page = 0;
  bool isFetching = false;

  String? currentQuery;
  String? currentCategory;

  ProductBloc({required this.apiClient}) : super(ProductInitial()) {
    on<FetchProducts>(_onFetchProducts);
    on<FetchRelatedProducts>(_onFetchRelatedProducts);
  }

  /// ✅ Main product fetching (with pagination, search, category)
  Future<void> _onFetchProducts(
      FetchProducts event, Emitter<ProductState> emit) async {
    if (isFetching) return;
    isFetching = true;

    try {
      if (event.reset) {
        // Reset for fresh fetch
        page = 0;
        currentQuery = event.query;
        currentCategory = event.category;
        emit(ProductLoading());
      }

      List<Product> currentProducts = [];
      if (state is ProductLoaded && !event.reset) {
        currentProducts = List.from((state as ProductLoaded).products);
      }

      String endpoint = "/products";
      Map<String, dynamic> params = {
        'limit': 20, // ✅ Fetch 20 at a time for pagination
        'skip': page * 20
      };

      if (event.query != null && event.query!.isNotEmpty) {
        endpoint = "/products/search";
        params = {'q': event.query, 'limit': 20, 'skip': page * 20};
      }

      if (event.category != null && event.category!.isNotEmpty) {
        endpoint = "/products/category/${event.category}";
        params = {'limit': 20, 'skip': page * 20};
      }

      final data = await apiClient.get(endpoint, params: params);

      final fetchedProducts = (data['products'] as List)
          .map((e) => Product.fromJson(e))
          .toList();

      if (fetchedProducts.isNotEmpty) page++;

      final allProducts =
          event.reset ? fetchedProducts : [...currentProducts, ...fetchedProducts];

      emit(ProductLoaded(
        products: allProducts,
        hasReachedMax: fetchedProducts.isEmpty, // stop when no more products
      ));
    } catch (e) {
      emit(ProductError(message: e.toString()));
    } finally {
      isFetching = false;
    }
  }

  /// ✅ Related products (load all in one request)
  Future<void> _onFetchRelatedProducts(
      FetchRelatedProducts event, Emitter<ProductState> emit) async {
    if (isFetching) return;
    isFetching = true;

    try {
      emit(ProductLoading());

      final data = await apiClient.get(
        '/products/category/${event.category}',
        params: {'limit': 100}, // ✅ fetch all related products
      );

      final relatedProducts = (data['products'] as List)
          .map((e) => Product.fromJson(e))
          .where((p) => p.id != null) // ✅ safety check
          .toList();

      emit(ProductLoaded(
        products: relatedProducts,
        hasReachedMax: true, // no pagination for related products
      ));
    } catch (e) {
      emit(ProductError(message: e.toString()));
    } finally {
      isFetching = false;
    }
  }
}
