import 'package:e_commerce_app/features/cart/bloc/cart_event.dart';
import 'package:e_commerce_app/features/cart/model/cart_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/wishlist_bloc.dart';
import '../../cart/bloc/cart_bloc.dart';
import '../../products/models/product_model.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size; // responsive helper
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Load wishlist when screen opens
    context.read<WishlistBloc>().add(LoadWishlist());

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.grey[100],
      appBar: AppBar(
        title: Text(
          "Wishlist",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: size.width * 0.05, //  responsive font
          ),
        ),
        elevation: 0,
        centerTitle: true,
        backgroundColor: isDark ? Colors.black : Colors.grey[100],
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),
      body: BlocBuilder<WishlistBloc, WishlistState>(
        builder: (context, state) {
          if (state is WishlistLoaded) {
            if (state.products.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Wishlist is empty",
                      style: TextStyle(fontSize: size.width * 0.04),
                    ),
                    SizedBox(height: size.height * 0.015),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.08,
                          vertical: size.height * 0.018,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context); // Or navigate to product list
                      },
                      child: Text(
                        "Browse Products",
                        style: TextStyle(fontSize: size.width * 0.04),
                      ),
                    )
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: EdgeInsets.all(size.width * 0.04),
              itemCount: state.products.length,
              itemBuilder: (context, index) {
                final product = state.products[index];

                return Container(
                  margin: EdgeInsets.only(bottom: size.height * 0.018),
                  padding: EdgeInsets.all(size.width * 0.03),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[900] : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: isDark ? Colors.grey.shade700 : Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      // Product Image
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          product.thumbnail,
                          width: size.width * 0.18, //  responsive size
                          height: size.width * 0.18,
                          fit: BoxFit.cover,
                        ),
                      ),
                      SizedBox(width: size.width * 0.03),

                      //  Product Title + Price
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: size.width * 0.04,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            SizedBox(height: size.height * 0.005),
                            Text(
                              "${product.price.toStringAsFixed(2)} \$",
                              style: TextStyle(
                                fontSize: size.width * 0.035,
                                color: isDark ? Colors.white70 : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Action Buttons (Add to cart + Delete)
                      Row(
                        children: [
                          // Add to cart button
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: Icon(Icons.shopping_cart,
                                  color: Colors.green,
                                  size: size.width * 0.06),
                              onPressed: () {
                                final cartItem = CartItem(product: product);
                                context.read<CartBloc>().add(AddToCart(item: cartItem));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Added to cart")),
                                );
                              },
                            ),
                          ),
                          SizedBox(width: size.width * 0.02),
                          // Delete button
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.red.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: Icon(Icons.delete,
                                  color: Colors.red,
                                  size: size.width * 0.06),
                              onPressed: () {
                                context
                                    .read<WishlistBloc>()
                                    .add(RemoveFromWishlist(product: product));

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text("Removed from wishlist")),
                                );
                              },
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                );
              },
            );
          }

          // Loading state
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
