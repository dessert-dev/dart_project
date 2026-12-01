import 'package:flutter/material.dart';

import 'drink.dart';

/// One item of the cloud menu (LAB 10), as delivered by the REST API.
/// The JSON shape is the one of https://fakestoreapi.com/products, and
/// `api/menu.json` (the coffee menu of this project) uses the same shape
/// plus the optional coffee fields `calories`, `tags`, `hasSizes`, `badge`.
class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String imageUrl;
  final double rating;
  final int reviewCount;

  // Optional coffee_house fields (safe defaults when the API has none).
  final int calories;
  final List<String> tags;
  final bool hasSizes;
  final String? badge;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    this.calories = 0,
    this.tags = const [],
    this.hasSizes = false,
    this.badge,
  });

  /// Categories of the coffee menu whose items come in S / M / L.
  static const _sizedCategories = {'Coffee', 'Cold', 'Tea'};

  /// JSON numbers arrive as `int` (695) or `double` (109.95).
  /// `as double` would crash on an int, so we read them as `num` and call
  /// `.toDouble()`. Missing or null fields get safe fallbacks.
  factory Product.fromJson(Map<String, dynamic> json) {
    final rawRating = json['rating'];
    final ratingMap = rawRating is Map ? rawRating : const <String, dynamic>{};
    final category = (json['category'] as String?) ?? 'other';
    final rawTags = json['tags'];

    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? 'Untitled',
      price: ((json['price'] as num?) ?? 0).toDouble(),
      description: (json['description'] as String?) ?? '',
      category: category,
      imageUrl: (json['image'] as String?) ?? '',
      rating: ((ratingMap['rate'] as num?) ?? 0).toDouble(),
      reviewCount: (ratingMap['count'] as num?)?.toInt() ?? 0,
      calories: (json['calories'] as num?)?.toInt() ?? 0,
      tags: rawTags is List ? rawTags.whereType<String>().toList() : const [],
      hasSizes: (json['hasSizes'] as bool?) ?? _sizedCategories.contains(category),
      badge: json['badge'] as String?,
    );
  }

  /// The API gives one picture per product. The carousel shows it three
  /// times (each page has its own background) to demonstrate PageView.
  List<String> get galleryImages => [imageUrl, imageUrl, imageUrl];

  String get deepLink => 'narxoz://store/product/$id';

  /// Adapter for the coffee_house widgets and the global cart (LW8 / LW9),
  /// which work with [Drink]. The id gets a prefix so it never collides
  /// with the ids of the local menu.
  Drink toDrink() => Drink(
    id: 'cloud_$id',
    name: title,
    category: category,
    description: description,
    price: price.round(),
    rating: rating,
    calories: calories,
    icon: Icons.local_cafe,
    color: const Color(0xFF6D4C41),
    tags: tags,
    hasSizes: hasSizes,
    badge: badge,
    image: imageUrl.isEmpty ? null : imageUrl,
  );
}
