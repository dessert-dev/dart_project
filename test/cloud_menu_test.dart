import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:coffee_house/main.dart';
import 'package:coffee_house/models/drink.dart';
import 'package:coffee_house/providers/cart_provider.dart';
import 'package:coffee_house/screens/product_list_screen.dart';
import 'package:coffee_house/services/product_service.dart';

final _body = jsonEncode([
  {
    'id': 1,
    'title': 'Test Latte',
    'price': 1600,
    'description': 'Double espresso with steamed milk.',
    'category': 'Coffee',
    'image': 'https://example.com/a.png',
    'rating': {'rate': 4.8, 'count': 120},
    'calories': 190,
    'tags': ['Hot', 'Milk'],
    'badge': 'Bestseller',
  },
  {
    'id': 2,
    'title': 'Test Cheesecake',
    'price': 1800,
    'description': 'Creamy New York style cheesecake.',
    'category': 'Dessert',
    'image': 'https://example.com/b.png',
    'rating': {'rate': 4.7, 'count': 80},
    'hasSizes': false,
  },
  {
    'id': 3,
    'title':
        'Very Long Caramel Macchiato With Vanilla Milk And A Golden Caramel Lattice',
    'price': 109.95,
    'description': 'Smooth and a little bit indulgent.',
    'category': 'Coffee',
    'image': 'https://example.com/c.png',
    'rating': {'rate': 3, 'count': 400},
  },
]);

ProductService _okService({void Function()? onCall}) => ProductService(
  client: MockClient((request) async {
    onCall?.call();
    return http.Response(_body, 200);
  }),
);

Widget _app(ProductService service, {double textScale = 1.0}) {
  return ChangeNotifierProvider(
    create: (_) => CartProvider(),
    child: MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: ProductListScreen(service: service),
    ),
  );
}

CartProvider _cart(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).first).read<CartProvider>();

Future<void> _openFeed(WidgetTester tester) async {
  await tester.pumpWidget(_app(_okService()));
  await tester.pumpAndSettle();
}

void main() {
  group('LAB 10 requirements', () {
    testWidgets('catalog has an entry point to the cloud menu', (tester) async {
      await tester.pumpWidget(const CoffeeApp());
      expect(find.byTooltip('Cloud menu'), findsOneWidget);
    });

    testWidgets('spinner while loading, then the product feed', (tester) async {
      final completer = Completer<http.Response>();
      final service = ProductService(
        client: MockClient((r) => completer.future),
      );

      await tester.pumpWidget(_app(service));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(http.Response(_body, 200));
      await tester.pumpAndSettle();

      expect(find.text('Test Latte'), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(Divider), findsWidgets);
    });

    testWidgets('error state shows Retry Connection and recovers', (
      tester,
    ) async {
      var online = false;
      final service = ProductService(
        client: MockClient((request) async {
          if (!online) throw http.ClientException('offline');
          return http.Response(_body, 200);
        }),
      );

      await tester.pumpWidget(_app(service));
      await tester.pumpAndSettle();

      expect(find.text('Retry Connection'), findsOneWidget);
      expect(find.text('No internet connection'), findsOneWidget);

      online = true;
      await tester.tap(find.text('Retry Connection'));
      await tester.pumpAndSettle();

      expect(find.text('Test Latte'), findsOneWidget);
      expect(find.text('Retry Connection'), findsNothing);
    });

    testWidgets('pull to refresh reloads the feed from the server', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(_app(_okService(onCall: () => calls++)));
      await tester.pumpAndSettle();
      expect(calls, 1);

      await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.text('Menu updated'), findsOneWidget);
    });

    testWidgets('failed refresh keeps the list and shows a snackbar', (
      tester,
    ) async {
      var online = true;
      final service = ProductService(
        client: MockClient((request) async {
          if (!online) throw http.ClientException('offline');
          return http.Response(_body, 200);
        }),
      );
      await tester.pumpWidget(_app(service));
      await tester.pumpAndSettle();

      online = false;
      await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.text('No internet connection'), findsOneWidget); // snackbar
      expect(find.text('Test Latte'), findsOneWidget); // list stays
      expect(find.text('Retry Connection'), findsNothing);
    });

    testWidgets('detail: Hero, carousel counter, swipe, category, share', (
      tester,
    ) async {
      await _openFeed(tester);
      expect(find.byType(Hero), findsWidgets); // thumbnails in the feed

      await tester.tap(find.text('Test Latte'));
      await tester.pumpAndSettle();

      expect(find.text('Product details'), findsOneWidget);
      expect(find.text('1 / 3'), findsOneWidget);
      expect(find.text('COFFEE'), findsOneWidget);
      expect(find.text('Double espresso with steamed milk.'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Share'));
      await tester.pumpAndSettle();
      expect(find.text('narxoz://store/product/1'), findsOneWidget);
    });
  });

  group('coffee_house features on the cloud feed', () {
    testWidgets('search, category chips and "N of M items"', (tester) async {
      await _openFeed(tester);
      expect(find.text('3 of 3 items'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'cheese');
      await tester.pump();
      expect(find.text('Test Cheesecake'), findsOneWidget);
      expect(find.text('Test Latte'), findsNothing);
      expect(find.text('1 of 3 items'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Dessert'));
      await tester.pump();
      expect(find.text('Test Cheesecake'), findsOneWidget);
      expect(find.text('Test Latte'), findsNothing);
    });

    testWidgets('nothing found state with Clear filters', (tester) async {
      await _openFeed(tester);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      expect(find.text('Nothing found'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await tester.pump();
      expect(find.text('Test Latte'), findsOneWidget);
    });

    testWidgets('favorites filter and list / grid toggle', (tester) async {
      await _openFeed(tester);

      await tester.tap(find.byTooltip('Add to favorites').first);
      await tester.pump();
      await tester.tap(find.text('Favorites'));
      await tester.pump();
      expect(find.text('Test Latte'), findsOneWidget);
      expect(find.text('Test Cheesecake'), findsNothing);

      await tester.tap(find.text('Favorites'));
      await tester.pump();
      await tester.tap(find.byTooltip('Show grid'));
      await tester.pumpAndSettle();
      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(Divider), findsNothing);
    });

    testWidgets('sorting by price (low to high)', (tester) async {
      await _openFeed(tester);
      await tester.tap(find.byTooltip('Sort'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Price: low to high'));
      await tester.pumpAndSettle();

      final first = tester.getTopLeft(find.text('Very Long Caramel Macchiato With Vanilla Milk And A Golden Caramel Lattice'));
      final latte = tester.getTopLeft(find.text('Test Latte'));
      expect(first.dy < latte.dy, isTrue); // 110 < 1600
    });

    testWidgets('swipe left deletes the item and UNDO restores it', (
      tester,
    ) async {
      await _openFeed(tester);

      await tester.drag(find.text('Test Latte'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(find.text('Test Latte'), findsNothing);
      expect(find.text('UNDO'), findsOneWidget);

      await tester.tap(find.text('UNDO'));
      await tester.pumpAndSettle();
      expect(find.text('Test Latte'), findsOneWidget);
    });

    testWidgets('quick add: sizes sheet for drinks, direct add for desserts', (
      tester,
    ) async {
      await _openFeed(tester);

      // Latte has sizes: the S / M / L sheet opens first.
      await tester.tap(find.byTooltip('Add to cart').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('size_large')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('confirmSize')));
      await tester.pumpAndSettle();
      expect(_cart(tester).totalCount, 1);
      expect(_cart(tester).items.first.size.label, 'L');
      expect(_cart(tester).items.first.drink.id, 'cloud_1');

      // Cheesecake has no sizes: added immediately.
      await tester.tap(find.byTooltip('Add to cart').first);
      await tester.pumpAndSettle();
      expect(_cart(tester).totalCount, 2);

      // The badge on the AppBar cart is live.
      expect(find.text('2'), findsOneWidget);

      // Toggle: tapping "Remove from cart" removes the line again.
      await tester.tap(find.byTooltip('Remove from cart').first);
      await tester.pumpAndSettle();
      expect(_cart(tester).totalCount, 1);
    });

    testWidgets('detail: favorite, size, quantity and add to the cart', (
      tester,
    ) async {
      await _openFeed(tester);
      await tester.tap(find.text('Test Latte'));
      await tester.pumpAndSettle();

      expect(find.text('Bestseller'), findsOneWidget); // badge
      expect(find.text('190 kcal'), findsOneWidget);
      expect(find.text('Milk'), findsOneWidget); // tag chip

      await tester.tap(find.byTooltip('Add to favorites'));
      await tester.pump();
      expect(find.byTooltip('Remove from favorites'), findsOneWidget);

      // Size and quantity are below the fold of the 800x600 test screen.
      await tester.ensureVisible(find.text('M'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('M'));
      await tester.pump();
      await tester.ensureVisible(find.byTooltip('Increase quantity'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Increase quantity'));
      await tester.pump();
      expect(find.textContaining('Add to Cart  3 800'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('addToCart')));
      await tester.pump();
      expect(_cart(tester).totalCount, 2);
      expect(_cart(tester).totalPrice, 3800); // (1600 + 300) x 2
    });
  });

  for (final size in const [Size(320, 568), Size(390, 844), Size(1024, 768)]) {
    testWidgets('list, grid and detail have no overflow at $size, text x1.5', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_app(_okService(), textScale: 1.5));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byTooltip('Show grid'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byTooltip('Show list'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Test Latte'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
