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
Global `CartBloc` (Lab 12, was `CartProvider` in Lab 9): swipe a line away (UNDO), quantity buttons, *Clear All* (UNDO),
total, **Checkout** sheet. Cart lines have ids `product_<id>`.
`FavoritesProvider` keeps the favorite product ids. The blocs and the providers sit above
`MaterialApp` (`MultiBlocProvider` + `MultiProvider`).

## Lab 11: offline persistence
Package `shared_preferences`. `main()` calls `WidgetsFlutterBinding.ensureInitialized()` and loads
`SharedPreferences` BEFORE `runApp()`, so the first frame already has the saved theme (no white flash).
- **Profile & Notes** screen (person icon in the menu AppBar): username + **Save**
  (`user_display_name`, header shows `Guest User` when empty), **Dark mode** switch
  (`app_theme_dark_mode`), notes with checkbox / delete + UNDO (`notes_list`, JSON via `NoteItem.toJson`).
- Cart (`cart_items`) and favorites (`favorite_ids`) are saved too and restored on a cold start.
- The menu itself is NOT cached: airplane mode still shows the error screen + Retry (LAB 10).
- Keys live in `lib/services/local_storage.dart`. Defense notes: `DEFENSE_LAB11.md`.

## Lab 12: BLoC
Packages `flutter_bloc` and `equatable`. Provider stays for simple shared state (theme, notes,
favorites); BLoC is used for the auth flow and the cart business logic.
- **Login** (`screens/login_screen.dart`, `blocs/auth/`): `AuthCubit` with the states
  `AuthInitial / AuthLoading / AuthSuccess(username, email) / AuthError(message)` (Equatable).
  `login()` checks `student@narxoz.kz` / `123456`, emits `AuthLoading`, waits ~1.5 s, then success or error.
  `BlocConsumer`: red floating SnackBar on error, navigation to the menu on success, spinner instead of
  the button while loading. Only the e-mail is remembered (`auth_email`); never the password
  (passwords/tokens belong in Keychain/KeyStore, e.g. `flutter_secure_storage`).
- **Cart** (`blocs/cart/`): `CartBloc` with events `AddProductEvent`, `RemoveProductEvent`,
  `ClearCartEvent` (+ `RemoveLineEvent`, `ChangeQuantityEvent`, `RestoreCartEvent` for UNDO) and the
  immutable `CartState(items, totalPrice, count)`. AppBar badge = `BlocBuilder<CartBloc, CartState>`.
  The cart is still saved to `cart_items` (LAB 11).
- **Log out**: Profile screen, Account section. The cart and favorites stay on the device.
- Demo account: `student@narxoz.kz` / `123456`. Defense notes: `DEFENSE_LAB12.md`.

## Lab 13: Camera & GPS
Packages `image_picker`, `geolocator`, `permission_handler`, `path_provider`.
- **Photo Journal** (`screens/journal_screen.dart`): open it from Profile -> **Photo Journal** tile.
  **Take Photo** (camera) / **Pick Gallery** (`imageQuality: 80, maxWidth: 1080`), preview in a rounded frame,
  **Fetch Current GPS Location** (also runs automatically after a photo): latitude, longitude, accuracy.
  Caption + **Save Entry to Diary** adds an entry to the feed (thumbnail, caption, coordinates, time);
  swipe left to delete, UNDO restores. Entries are saved in `journal_entries` (`JournalProvider`, JSON).
- **Permissions**: Android manifest (`CAMERA`, `ACCESS_FINE/COARSE_LOCATION`, `READ_MEDIA_IMAGES`,
  `READ_EXTERNAL_STORAGE` up to API 32), iOS `Info.plist` usage descriptions. Runtime flow: camera via
  `permission_handler`, location via `geolocator\## Endpoint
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
  main.dart                       async main (prefs pre-load), MultiBlocProvider + MultiProvider, light/dark MaterialApp
  blocs/      auth/ (auth_cubit, auth_state), cart/ (cart_bloc, cart_event, cart_state)   LAB 12
  models/     drink.dart (Drink, CartItem, formatPrice), note_item.dart, journal_entry.dart (LAB 13), product.dart (fromJson, toDrink), sort_mode.dart
  providers/  favorites_provider.dart, settings_provider.dart, notes_provider.dart, journal_provider.dart (LAB 13)
  services/   product_service.dart (http + timeout + error handling), local_storage.dart (prefs keys),
              photo_service.dart, location_service.dart (LAB 13: camera/gallery, GPS)
  screens/    product_list_screen.dart (home), product_detail_screen.dart, cart_screen.dart,
              login_screen.dart (LAB 12), journal_screen.dart (LAB 13), profile_screen.dart (LAB 11: name, dark mode, notes; LAB 12: log out)
  widgets/    catalog_list_tile, catalog_grid_card, catalog_header, size_picker_sheet,
              drink_banner, product_image, image_carousel, share_sheet, error_view,
              empty_favorites, no_results, journal_photo (LAB 13), mini_icon_button, swipe_*_background
api/menu.json   the menu served to the app
assets/images/  18 pictures (640x640 jpg)
ios/            generated for LAB 13 (Info.plist usage descriptions); android/ manifest has the LAB 13 permissions
test/           menu_test, favorites_provider_test, product_test, product_service_test,
                product_image_test, lab11_storage_test, profile_screen_test,
                auth_cubit_test, cart_bloc_test, login_screen_test (LAB 12),
                journal_provider_test, journal_screen_test (LAB 13), test_helpers
```

## Run
```
flutter pub get
flutter run -d chrome     # or any emulator
flutter test
```
Screen state: `StatefulWidget` + `setState`. Auth and cart: `flutter_bloc`; other shared state (favorites, theme, notes): `provider`.
Colors come from `Theme.of(context).colorScheme`, so every screen works in light and dark.
Note: keep the project path free of special characters such as "№".
