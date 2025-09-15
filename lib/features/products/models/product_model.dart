import 'package:hive/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 0)
class Product {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final double price;

  @HiveField(4)
  final String thumbnail;

  @HiveField(5)
  final String category;

  @HiveField(6)
  final double rating;

  @HiveField(7)
  final List<String> images;

  @HiveField(8)
  final List<Review> reviews; // Local reviews

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.thumbnail,
    this.category = "",
    this.rating = 0,
    this.images = const [],
    this.reviews = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        price: (json['price'] as num).toDouble(),
        thumbnail: json['thumbnail'],
        category: json['category'] ?? "",
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        images: (json['images'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        reviews: (json['reviews'] as List<dynamic>?)
                ?.map((e) => Review.fromJson(e))
                .toList() ??
            [],
      );
}

@HiveType(typeId: 1)
class Review {
  @HiveField(0)
  final String user;

  @HiveField(1)
  final String comment;

  @HiveField(2)
  final int rating;

  const Review({
    required this.user,
    required this.comment,
    required this.rating,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        user: json['reviewerName'] ?? "xyz",
        comment: json['comment'] ?? "",
        rating: (json['rating'] as int?) ?? 0,
      );
}
