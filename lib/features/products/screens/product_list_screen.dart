import 'dart:async';
import 'package:e_commerce_app/core/utils/responsive_helper.dart';
import 'package:e_commerce_app/features/cart/screens/cart_screen.dart';
import 'package:e_commerce_app/features/products/bloc/product_bloc.dart';
import 'package:e_commerce_app/features/products/screens/product_detail_screen.dart';
import 'package:e_commerce_app/features/wishlist/screens/wishlist_screen.dart';
import 'package:e_commerce_app/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductListScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;

  const ProductListScreen({super.key, this.onToggleTheme});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ScrollController _scrollController = ScrollController();
  String? selectedCategory;
  String searchQuery = "";
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Initial fetch
    context.read<ProductBloc>().add(const FetchProducts());

    // Pagination on scroll
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        context.read<ProductBloc>().add(FetchProducts(
          query: searchQuery,
          category: selectedCategory,
        ));
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF5F7F2),

      // Custom AppBar
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(130),
        child: Column(
          children: [
            // Top bar
            Container(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
              color: Theme.of(context).appBarTheme.backgroundColor,
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Good deals",
                      style: TextStyle(
                        fontSize: size.width * 0.05,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).appBarTheme.foregroundColor,
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          tooltip: Theme.of(context).brightness == Brightness.dark
                              ? "Switch to Light Mode"
                              : "Switch to Dark Mode",
                          icon: Icon(
                            Theme.of(context).brightness == Brightness.dark
                                ? Icons.wb_sunny
                                : Icons.nightlight_round,
                            size: size.width * 0.06,
                            color: Theme.of(context).appBarTheme.foregroundColor,
                          ),
                          onPressed: widget.onToggleTheme,
                        ),
                        IconButton(
                          icon: const Icon(Icons.favorite_border),
                          onPressed: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const WishlistScreen()));
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.shopping_cart_outlined),
                          onPressed: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const CartScreen()));
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Search + Filter
            Padding(
              padding: EdgeInsets.all(size.width * 0.03),
              child: Row(
                children: [
                  // Search Field
                  Expanded(
                    child: TextField(
                      onChanged: (value) {
                        searchQuery = value;

                        // Debounce API calls
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 500), () {
                          context.read<ProductBloc>().add(FetchProducts(
                                query: searchQuery,
                                category: selectedCategory,
                                reset: true,
                              ));
                        });
                      },
                      decoration: InputDecoration(
                        hintText: "Search products...",
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Filter Dropdown
                  DropdownButton<String>(
                    hint: const Text("Category"),
                    value: selectedCategory,
                    onChanged: (value) {
                      setState(() => selectedCategory = value);
                      context.read<ProductBloc>().add(FetchProducts(
                            query: searchQuery,
                            category: selectedCategory,
                            reset: true,
                          ));
                    },
                    items: [
                      "smartphones",
                      "laptops",
                      "fragrances",
                      "skincare",
                      "groceries",
                    ]
                        .map((cat) =>
                            DropdownMenuItem(value: cat, child: Text(cat)))
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // Products Grid
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          if (state is ProductLoading && !(state is ProductLoaded)) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProductLoaded) {
            if (state.products.isEmpty) {
              return const Center(child: Text("No Products Found"));
            }

            // Responsive columns
            int crossAxisCount = 2;
            if (ResponsiveHelper.isTablet(context)) crossAxisCount = 3;
            if (ResponsiveHelper.isDesktop(context)) crossAxisCount = 4;
            if (size.width > 1400) crossAxisCount = 6;

            return GridView.builder(
              controller: _scrollController,
              padding: EdgeInsets.all(size.width * 0.04),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: size.width * 0.03,
                mainAxisSpacing: size.height * 0.02,
                childAspectRatio: 0.68,
              ),
              itemCount: state.products.length,
              itemBuilder: (context, index) {
                final product = state.products[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ProductDetailScreen(product: product)),
                    );
                  },
                  child: ProductCard(product: product),
                );
              },
            );
          }

          if (state is ProductError) {
            return Center(
              child: Text(state.message,
                  style: const TextStyle(color: Colors.red)),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
