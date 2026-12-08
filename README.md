# Bean & Brew (coffee_house)

A coffee-ordering app with **one menu, loaded from the cloud** (LAB 10).
The home screen is the menu; details and the cart use the same gestures and states.

## Menu (home screen)
- Data: REST endpoint `ProductService.endpoint`, by default
  `https://raw.githubusercontent.com/dessert-dev/dart_project/main/api/menu.json`
  (18 drinks and desserts; the photos are also bundled in `assets/images/`).
- **3 UI states:** spinner, feed, error screen with **Retry Connection**.
- **List Feed** (`ListView.separated`) and **Grid** (`GridView.builder`, 2 columns), one button toggles.
- **Search** (debounced: filters 300 ms after you stop typing), **category chips**
  (built from the loaded data), **Favorites** filter, **sorting**.
- **Pull-to-refresh** re-downloads the menu ("Menu updated"); if the network fails,
  the list stays and a SnackBar explains.
- The café menu cannot be deleted by a customer: in the full menu **swipe right = favorite**
  (item springs back); swipe left does nothing. In the **Favorites** view **swipe left = remove
  from favorites** (`Dismissible`, `ValueKey(id)`, red background, `Icons.delete`) with **UNDO**;
  the filled heart does the same. No favorites: "No favorites yet" + **Browse menu**.
- Quick **add-to-cart toggle** on every row / card (S / M / L sheet for drinks). Tapping it
  again removes ALL sizes of that product and offers **UNDO**. Live badge on the cart icon.
- If a photo cannot be downloaded (offline), the bundled copy from `assets/images/` is shown.

## Detail screen
`Hero` photo, `PageView.builder` carousel (`1 / 3` counter, animated dots). With one photo
per product the three pages are three views of it: whole, full-bleed, close-up; a product with
an `images` list shows those photos. Also: favorite button, badge, tags, calories, size,
quantity, sticky **Add to Cart** bar (the SnackBar *CART* action opens the cart) and
**Share** (`narxoz://store/product/{id}`).

## Cart and favorites
Global `CartProvider` (Lab 9): swipe a line away (UNDO), quantity buttons, *Clear All* (UNDO),
total, **Checkout** sheet. Cart lines have ids `product_<id>`.
`FavoritesProvider` keeps the favorite product ids. Both providers sit above `MaterialApp`
(`MultiProvider`).

## Lab 11: offline persistence
Package `shared_preferences`. `main()` calls `WidgetsFlutterBinding.ensureInitialized()` and loads
`SharedPreferences` BEFORE `runApp()`, so the first frame already has the saved theme (no white flash).
- **Profile & Notes** screen (person icon in the menu AppBar): username + **Save**
  (`user_display_name`, header shows `Guest User` when empty), **Dark mode** switch
  (`app_theme_dark_mode`), notes with checkbox / delete + UNDO (`notes_list`, JSON via `NoteItem.toJson`).
- Cart (`cart_items`) and favorites (`favorite_ids`) are saved too and restored on a cold start.
- The menu itself is NOT cached: airplane mode still shows the error screen + Retry (LAB 10).
- Keys live in `lib/services/local_storage.dart`. Defense notes: `DEFENSE_LAB11.md`.

## Endpoint
```
flutter run                                                            # menu.json from GitHub
flutter run --dart-define=MENU_URL=https://fakestoreapi.com/products   # FakeStore demo
```
`api/menu.json` has the FakeStore shape plus optional `calories`, `tags`, `hasSizes`,
`badge`, `images`. Image URLs of the form `.../assets/images/<name>.jpg` get the offline
fallback to the bundled copy.
Android release builds need `<uses-permission android:name="android.permission.INTERNET"/>`
in `android/app/src/main/AndroidManifest.xml`.

**Offline test:** run with Wi-Fi, turn on Airplane mode, pull to refresh (SnackBar, list stays);
restart in Airplane mode (error screen); turn it off and press **Retry Connection**.

## Structure
```
lib/
  main.dart                       async main (prefs pre-load), MultiProvider, light/dark MaterialApp
  models/     drink.dart (Drink, CartItem, formatPrice), note_item.dart, product.dart (fromJson, toDrink), sort_mode.dart
  providers/  cart_provider.dart, favorites_provider.dart, settings_provider.dart, notes_provider.dart
  services/   product_service.dart (http + timeout + error handling), local_storage.dart (prefs keys)
  screens/    product_list_screen.dart (home), product_detail_screen.dart, cart_screen.dart,
              profile_screen.dart (LAB 11: name, dark mode, notes)
  widgets/    catalog_list_tile, catalog_grid_card, catalog_header, size_picker_sheet,
              drink_banner, product_image, image_carousel, share_sheet, error_view,
              empty_favorites, no_results, mini_icon_button, swipe_*_background
api/menu.json   the menu served to the app
assets/images/  18 pictures (640x640 jpg)
test/           menu_test, cart_provider_test, favorites_provider_test,
                product_test, product_service_test, product_image_test,
                lab11_storage_test, profile_screen_test
```

## Run
```
flutter pub get
flutter run -d chrome     # or any emulator
flutter test
```
Screen state: `StatefulWidget` + `setState`. Shared state (cart, favorites): `provider`.
Colors come from `Theme.of(context).colorScheme`, so every screen works in light and dark.
Note: keep the project path free of special characters such as "№".
