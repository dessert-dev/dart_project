import 'package:flutter/material.dart';

import '../models/drink.dart';

/// Gradient banner with a big icon and the drink photo on top of it.
/// Uses a Stack, so extra widgets (favorite button, badge) can be placed
/// over the picture via [overlays]. It fills whatever size its parent gives it.
///
/// The photo may be a bundled asset (`assets/...`) or a network URL (LAB 10).
/// If [heroTag] is set, only the picture (not the overlay buttons) is a Hero.
class DrinkBanner extends StatelessWidget {
  final Drink drink;
  final double iconSize;
  final List<Widget> overlays;
  final String? heroTag;

  const DrinkBanner({
    super.key,
    required this.drink,
    this.iconSize = 48,
    this.overlays = const [],
    this.heroTag,
  });

  Widget _photo(String path) {
    final fallback = const SizedBox.shrink();
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        cacheWidth: 480,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }
    return Image.asset(
      path,
      fit: BoxFit.cover,
      cacheWidth: 480,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    final base = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [drink.color, Color.lerp(drink.color, Colors.black, 0.4)!],
        ),
      ),
      child: Stack(
        children: [
          Center(child: Icon(drink.icon, size: iconSize, color: Colors.white)),
          // Photo. If it is missing / offline, the icon above stays visible.
          if (drink.image != null) Positioned.fill(child: _photo(drink.image!)),
        ],
      ),
    );
    final visual = heroTag == null ? base : Hero(tag: heroTag!, child: base);
    if (overlays.isEmpty) return visual;
    return Stack(
      fit: StackFit.expand,
      children: [Positioned.fill(child: visual), ...overlays],
    );
  }
}
