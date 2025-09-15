import 'package:e_commerce_app/features/cart/bloc/cart_bloc.dart';
import 'package:e_commerce_app/features/cart/bloc/cart_event.dart';
import 'package:e_commerce_app/features/cart/bloc/cart_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _cartLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_cartLoaded) {
      context.read<CartBloc>().add(LoadCart());
      _cartLoaded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Shopping Cart",
            style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: colors.onBackground,
      ),
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          if (state is CartLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CartLoaded) {
            if (state.items.isEmpty) {
              return Center(
                child: Text(
                  "Your cart is empty 🛒",
                  style: theme.textTheme.titleMedium,
                ),
              );
            }

            final total = state.items.fold(
              0.0,
              (sum, item) => sum + item.product.price * item.quantity,
            );

            return Column(
              children: [
                // Cart Items
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.all(isTablet ? 24 : 16),
                    itemCount: state.items.length,
                    itemBuilder: (context, index) {
                      final cartItem = state.items[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: EdgeInsets.all(isTablet ? 16 : 12),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: theme.dividerColor),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            //  Product Image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                cartItem.product.thumbnail,
                                width: isTablet ? 90 : 60,
                                height: isTablet ? 90 : 60,
                                fit: BoxFit.cover,
                              ),
                            ),
                            SizedBox(width: isTablet ? 20 : 12),

                            //  Title + Price
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cartItem.product.title,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontSize: isTablet ? 20 : 16,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "${cartItem.product.price.toStringAsFixed(2)} \$",
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: isTablet ? 16 : 14,
                                      color: colors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            //  Quantity + Delete
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  iconSize: isTablet ? 28 : 22,
                                  color: colors.primary,
                                  onPressed: () {
                                    context.read<CartBloc>().add(
                                          DecreaseQuantity(item: cartItem),
                                        );
                                  },
                                ),
                                Text(
                                  "${cartItem.quantity}",
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontSize: isTablet ? 20 : 16,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  iconSize: isTablet ? 28 : 22,
                                  color: colors.primary,
                                  onPressed: () {
                                    context.read<CartBloc>().add(
                                          IncreaseQuantity(item: cartItem),
                                        );
                                  },
                                ),
                                // Delete
                                Container(
                                  margin: EdgeInsets.only(left: isTablet ? 12 : 8),
                                  decoration: BoxDecoration(
                                    color: colors.errorContainer,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: Icon(Icons.delete,
                                        color: colors.error,
                                        size: isTablet ? 26 : 20),
                                    onPressed: () {
                                      context.read<CartBloc>().add(
                                            RemoveFromCart(item: cartItem),
                                          );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Section
                Container(
                  padding: EdgeInsets.all(isTablet ? 28 : 20),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Subtotal",
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontSize: isTablet ? 20 : 16,
                              )),
                          Text(
                            "${total.toStringAsFixed(2)} \$",
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: isTablet ? 22 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
                            padding: EdgeInsets.symmetric(
                                vertical: isTablet ? 20 : 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            // Checkout action
                          },
                          child: Text(
                            "Make a purchase",
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontSize: isTablet ? 18 : 16,
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
