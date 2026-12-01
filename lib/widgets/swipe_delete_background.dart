import 'package:flutter/material.dart';

/// Red background with a trash icon, revealed while an item is swiped
/// right-to-left (the item is only hidden from the menu, with UNDO).
class SwipeDeleteBackground extends StatelessWidget {
  final BorderRadius? borderRadius;

  const SwipeDeleteBackground({super.key, this.borderRadius});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration:
          BoxDecoration(color: scheme.error, borderRadius: borderRadius),
      child: Icon(Icons.delete, color: scheme.onError),
    );
  }
}
