import 'package:coffee_house/widgets/journal_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// 1x1 transparent PNG.
const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

void main() {
  testWidgets('a web photo saved as a data: url is shown from memory',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: JournalPhoto(path: 'data:image/png;base64,$_png'),
    ));
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<MemoryImage>());
  });

  testWidgets('a broken data: url shows the placeholder', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: JournalPhoto(path: 'data:'),
    ));
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
  });
}
