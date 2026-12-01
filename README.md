# Bean & Brew (coffee_house)

A coffee-ordering app where **the whole app is a Smart Catalog** (LW8):
the home screen is the catalog, and every other screen (details, cart) uses
the same gestures and states.

## Features
**Catalog (home screen)**
- **List Feed** (`ListView.separated`, dividers) and **Grid Catalog**
  (`GridView.builder`, 2 columns, `childAspectRatio: 0.72`); one button toggles
- **Photos** for every item (`assets/images/*.jpg`) with an icon fallback
- **Search**, **category chips**, **Favorites** filter, **sorting** (price, rating, name)
- **Pull-to-Refresh** (`RefreshIndicator`, 1.5 s fake request): a new arrival
  appears at index 0 (6 different arrivals: Mocha, Caramel Macchiato, Hot Chocolate, Brownie, Cold Brew, Lemon Tea)
- **Swipe left = delete** (`Dismissible`, `ValueKey(id)`, red background, `Icons.delete`)
  with an **UNDO** SnackBar that restores the item at its original index
- **Swipe right = favorite** (pink background, the item stays)
- Quick **add-to-cart** and **favorite** buttons on every row / card
- **Empty state** ("Catalog is Empty" + *Reset Catalog*) and a separate
  **"Nothing found"** state with *Clear filters*

**Size sheet** (S 250 ml / M 350 ml / L 450 ml, each with its price) opens when a drink is added to the cart.

**Detail screen**: photo with favorite button and badge, size picker (S/M/L),
quantity, sticky "Add to cart" bar, SnackBar with a *CART* shortcut.

**Cart**: swipe a line away (UNDO), quantity buttons, *Clear* (UNDO),
total with item count, **Checkout** bottom sheet (order summary, "Place order").

## Lab 9: global cart with Provider
- `lib/providers/cart_provider.dart`: `CartProvider extends ChangeNotifier`
  (add, toggle, changeQuantity, removeLine / restoreLine, clear / restoreAll,
  totalCount, totalPrice). Every change calls `notifyListeners()`.
- `main.dart`: `ChangeNotifierProvider` wraps `MaterialApp`, so all screens share one cart.
- **Screen 1 (catalog):** 12 products, each with an "Add to Cart" **toggle**
  (add / remove). For drinks a **size sheet (S / M / L)** opens first; desserts
  are added directly. The AppBar cart icon has a **live badge**.
- **Screen 2 (cart):** list of selected products, a remove button per line
  (also swipe + UNDO), quantity buttons, total price, **Clear All** (UNDO) and Checkout.
- Changes on screen 2 appear on screen 1 immediately (see `LAB 9` tests).

## Lab 10: Cloud Product Explorer & Detail Carousel
Open it with the **cloud icon** in the catalog AppBar. Data comes from the
REST API `https://fakestoreapi.com/products` (default endpoint). The screen is
the Smart Catalog of this app, fed by the network instead of a local list.

**Lab 10 requirements**
- **Model:** `models/product.dart`: `Product` (`id`, `title`, `price`,
  `description`, `category`, `imageUrl`, `rating`, `reviewCount`).
  `Product.fromJson` reads numbers as `num` + `.toDouble()` (an int price never
  crashes); missing fields get safe fallbacks.
- **HTTP:** `services/product_service.dart`: `http.get` + 10 s timeout +
  `try / catch`, codes `200`, `404`, `5xx`, offline (`ClientException`),
  invalid JSON.
- **3 UI states:** spinner, feed (`ListView.separated`, thumbnail, title,
  rating, `RefreshIndicator` = real re-download), error screen with
  **Retry Connection**. A failed pull-to-refresh keeps the list and shows a snackbar.
- **Detail:** `Hero(tag: 'product_image_${id}')`, `PageView.builder` carousel
  with `1 / 3` counter and animated dots, category badge, description, sticky
  **Add to Cart** bar.
- **Share:** bottom sheet with `narxoz://store/product/{id}` and a copy button.

**coffee_house features on the cloud feed**
- List Feed / Grid Catalog toggle, search, category chips (built from the
  loaded data), Favorites filter, sorting.
- Swipe left = delete + UNDO, swipe right = favorite, "Nothing found" and
  "Catalog is Empty" (*Reset Catalog* restores the last server response).
- Quick add-to-cart toggle with the **S / M / L size sheet**, live cart badge,
  the same global `CartProvider` and cart screen as the catalog.
- Detail: favorite button, badge, tags, calories, size picker, quantity,
  total on the sticky button.
- `Product.toDrink()` adapts a product to `Drink`, so the existing widgets
  (`CatalogListTile`, `CatalogGridCard`, `DrinkBanner`, `CartScreen`) are reused.
  `DrinkBanner` now shows network photos too and has an optional `heroTag`.

The API gives one picture per product, so the carousel repeats it on three
pages. The deep link is only displayed (no intent filter). Prices are shown
as whole numbers in the cart and lists (a fractional API price is rounded).

**Coffee menu instead of the demo store.** `api/menu.json` is this project's
own menu (18 items, with calories, tags, badges, sizes) in the same JSON shape.
Push the repo to GitHub and run:
```
flutter run --dart-define=MENU_URL=https://raw.githubusercontent.com/<user>/coffee_house/main/api/menu.json
```
(images are the bundled `assets/images/*.jpg`, so they also work offline).
Items without `hasSizes` get S / M / L only in the categories Coffee, Cold, Tea.

**Android release builds:** add `<uses-permission android:name="android.permission.INTERNET"/>`
to `android/app/src/main/AndroidManifest.xml` (debug runs already have it).

**Offline test:** run with Wi-Fi, turn on Airplane mode, pull to refresh
(snackbar, list stays); restart in Airplane mode (error screen); turn it off
and press **Retry Connection**.

New files: `models/product.dart`, `services/product_service.dart`,
`screens/product_list_screen.dart`, `screens/product_detail_screen.dart`,
`widgets/` error_view, image_carousel, product_image, share_sheet; `api/menu.json`;
tests `product_test`, `product_service_test`, `cloud_menu_test`.
Details for the defense: `DEFENSE_LAB10.md`.

## Structure
```
lib/
  main.dart
  models/   drink.dart (Drink, CartItem, formatPrice), sort_mode.dart
  providers/ cart_provider.dart  (ChangeNotifier, Lab 9)
  data/     drinks.dart (seed menu), new_arrivals.dart (pull-to-refresh items)
  screens/  catalog_screen.dart (home), detail_screen.dart, cart_screen.dart
  widgets/  catalog_list_tile, catalog_grid_card, catalog_header, size_picker_sheet,
            drink_banner, mini_icon_button, empty_catalog, no_results,
            swipe_delete_background, swipe_favorite_background
assets/images/  18 drink / dessert pictures (640x640 jpg)
test/           catalog_test.dart, widget_test.dart, cart_provider_test.dart
```

## Run
```
flutter pub get
flutter run -d chrome     # or any emulator
flutter test
```
Catalog state: `StatefulWidget` + `setState`. Cart state: `provider` package.
Note: keep the project path free of special characters such as "№".
