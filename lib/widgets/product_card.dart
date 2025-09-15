import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../features/products/models/product_model.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    //  Responsive helpers
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    // Scale values dynamically
    final cardPadding = width * 0.025; // ~10px on 400px width
    final imageBorderRadius = width * 0.03; // ~12px
    final titleFontSize = width * 0.032; // ~13px
    final priceFontSize = width * 0.035; // ~14px
    final iconSize = width * 0.045; // ~18px
    final buttonPadding = width * 0.015; // ~6px

    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(width * 0.04),
        border: Border.all(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: width * 0.02,
              offset: Offset(0, height * 0.005),
            ),
        ],
      ),
      padding: EdgeInsets.all(cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //  Product Image
          ClipRRect(
            borderRadius: BorderRadius.circular(imageBorderRadius),
            child: AspectRatio(
              aspectRatio: 1, // square card
              child: CachedNetworkImage(
                imageUrl: product.thumbnail,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                ),
              ),
            ),
          ),
          SizedBox(height: height * 0.012),

          // Product Title
          Text(
            product.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          SizedBox(height: height * 0.007),

          // Price + Add Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "\$${product.price}",
                style: TextStyle(
                  fontSize: priceFontSize,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.white : Colors.black,
                  borderRadius: BorderRadius.circular(width * 0.02),
                ),
                padding: EdgeInsets.all(buttonPadding),
                child: Icon(
                  Icons.add,
                  color: isDark ? Colors.black : Colors.white,
                  size: iconSize,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
