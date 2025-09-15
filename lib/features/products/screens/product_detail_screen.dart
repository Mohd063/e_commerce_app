import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:e_commerce_app/features/cart/bloc/cart_bloc.dart';
import 'package:e_commerce_app/features/cart/bloc/cart_event.dart';
import 'package:e_commerce_app/features/cart/model/cart_model.dart';
import 'package:e_commerce_app/features/products/bloc/product_bloc.dart';
import 'package:e_commerce_app/features/products/models/product_model.dart';
import 'package:e_commerce_app/features/wishlist/bloc/wishlist_bloc.dart';
import 'package:e_commerce_app/widgets/product_card.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  @override
  void initState() {
    super.initState();
    // ✅ Avoid fetching products again to not reset main product list
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: isDark ? Colors.white : Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.05, vertical: size.height * 0.015),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  widget.product.thumbnail,
                  height: size.height * 0.35,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: size.height * 0.35,
                    color: Colors.grey[300],
                    child: const Center(child: Icon(Icons.error)),
                  ),
                ),
              ),
            ),
            SizedBox(height: size.height * 0.025),

            // Title
            Text(
              widget.product.title,
              style: TextStyle(
                fontSize: size.width * 0.055,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            SizedBox(height: size.height * 0.008),

            // Price
            Text(
              "\$${widget.product.price.toStringAsFixed(2)}",
              style: TextStyle(
                fontSize: size.width * 0.05,
                fontWeight: FontWeight.w600,
                color: Colors.green,
              ),
            ),
            SizedBox(height: size.height * 0.02),

            // Description
            Text(
              "Description",
              style: TextStyle(
                fontSize: size.width * 0.045,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            SizedBox(height: size.height * 0.008),
            Text(
              widget.product.description,
              style: TextStyle(
                fontSize: size.width * 0.038,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.4,
              ),
            ),
            SizedBox(height: size.height * 0.02),

            // Reviews
            Text(
              "Reviews",
              style: TextStyle(
                fontSize: size.width * 0.045,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            SizedBox(height: size.height * 0.008),
            widget.product.reviews.isNotEmpty
                ? Column(
                    children: widget.product.reviews.map((review) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Text(
                            review.user.isNotEmpty ? review.user[0].toUpperCase() : "A",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          review.user,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              review.comment,
                              style: TextStyle(color: isDark ? Colors.white70 : Colors.black87),
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: List.generate(5, (index) {
                                return Icon(
                                  index < review.rating ? Icons.star : Icons.star_border,
                                  size: 16,
                                  color: Colors.amber,
                                );
                              }),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  )
                : Text(
                    "No reviews yet.",
                    style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                  ),
            SizedBox(height: size.height * 0.02),

            // Related Products
            // Related Products
BlocBuilder<ProductBloc, ProductState>(
  builder: (context, state) {
    if (state is ProductLoaded) {
      final catA = widget.product.category.trim().toLowerCase();

      final relatedProducts = state.products.where((p) {
        final catB = p.category.trim().toLowerCase();
        return p.id != widget.product.id &&
            catA.isNotEmpty &&
            catB.isNotEmpty &&
            catA == catB;
      }).toList();

      if (relatedProducts.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            "No related products available",
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Related Products",
            style: TextStyle(
              fontSize: size.width * 0.045,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          SizedBox(height: size.height * 0.01),

          // ✅ Wrap ListView in fixed height
          SizedBox(
            height: size.height * 0.35, 
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: relatedProducts.length,
              separatorBuilder: (_, __) => SizedBox(width: size.width * 0.03),
              itemBuilder: (context, index) {
                final product = relatedProducts[index];
                return SizedBox(
                  width: size.width * 0.45, // fixed width for horizontal item
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailScreen(product: product),
                        ),
                      );
                    },
                    child: ProductCard(product: product),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else if (state is ProductLoading) {
      return Center(child: CircularProgressIndicator());
    } else {
      return SizedBox.shrink();
    }
  },
),


            SizedBox(height: size.height * 0.15),
          ],
        ),
      ),

      // Bottom Buttons: Wishlist + Add to Cart
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.04, vertical: size.height * 0.015),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  context.read<WishlistBloc>().add(AddToWishlist(product: widget.product));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Added to Wishlist")),
                  );
                },
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: size.height * 0.018),
                  side: BorderSide(color: isDark ? Colors.white70 : Colors.black54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.favorite_border),
                label: Text("Wishlist", style: TextStyle(fontSize: size.width * 0.038)),
              ),
            ),
            SizedBox(width: size.width * 0.03),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  final cartItem = CartItem(product: widget.product, quantity: 1);
                  context.read<CartBloc>().add(AddToCart(item: cartItem));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Added to Cart")),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: size.height * 0.018),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.shopping_cart_outlined),
                label: Text("Add to Cart", style: TextStyle(fontSize: size.width * 0.038)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
