import 'package:flutter/material.dart';

/// Placeholder shown in the Favorites view when nothing is saved yet.
class EmptyFavorites extends StatelessWidget {
  final VoidCallback onBrowse;

  const EmptyFavorites({super.key, required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 72,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            const Text(
              'No favorites yet',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap ♡ or swipe right on a drink to save it',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onBrowse,
              icon: const Icon(Icons.local_cafe_outlined),
              label: const Text('Browse menu'),
            ),
          ],
        ),
      ),
    );
  }
}
