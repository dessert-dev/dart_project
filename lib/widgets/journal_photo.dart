import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// A picture of the journal. Local file on Android / iOS, a blob url on web
/// (dart:io File cannot be used in the browser). A missing / broken file shows
/// a placeholder instead of throwing.
class JournalPhoto extends StatelessWidget {
  final String path;
  final BoxFit fit;

  const JournalPhoto({super.key, required this.path, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget broken(BuildContext _, Object error, StackTrace? stack) =>
        ColoredBox(
          color: scheme.surfaceContainerHighest,
          child: Center(
            child: Icon(Icons.broken_image_outlined,
                color: scheme.onSurfaceVariant),
          ),
        );
    return kIsWeb
        ? Image.network(path, fit: fit, errorBuilder: broken)
        : Image.file(File(path), fit: fit, errorBuilder: broken);
  }
}
