import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/drink.dart';
import '../../services/local_storage.dart';
import 'cart_event.dart';
import 'cart_state.dart';

/// The global shopping cart as an event-driven BLoC (LAB 12).
///
/// UI -> `add(Event)` -> `on<Event>` handler -> `emit(new CartState)` -> UI.
class CartBloc extends Bloc<CartEvent, CartState> {
  final SharedPreferences? _prefs;

  /// With [prefs] the cart is loaded on creation and saved after every
  /// change (LAB 11 format and key). Without it the cart is in memory only.
  CartBloc({SharedPreferences? prefs})
      : _prefs = prefs,
        super(CartState(_load(prefs))) {
    on<AddProductEvent>(_onAdd);
    on<RemoveProductEvent>(_onRemoveProduct);
    on<ClearCartEvent>((event, emit) => emit(CartState()));
    on<RemoveLineEvent>(_onRemoveLine);
    on<ChangeQuantityEvent>(_onChangeQuantity);
    on<RestoreCartEvent>((event, emit) => emit(CartState(event.items)));
  }

  static List<CartItem> _load(SharedPreferences? prefs) {
    final raw = prefs?.getString(LocalStorage.cartItems);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(CartItem.fromJson)
            .toList();
      }
    } catch (_) {
      // corrupt data: start with an empty cart
    }
    return const [];
  }

  void _onAdd(AddProductEvent event, Emitter<CartState> emit) {
    final drink = event.product.toDrink(); // id becomes `product_<id>`
    final items = List<CartItem>.of(state.items);
    final index = items.indexWhere(
      (i) => i.drink.id == drink.id && i.size == event.size,
    );
    if (index == -1) {
      items.add(
        CartItem(drink: drink, size: event.size, quantity: event.quantity),
      );
    } else {
      items[index] = items[index].copyWith(
        quantity: items[index].quantity + event.quantity,
      );
    }
    emit(CartState(items));
  }

  void _onRemoveProduct(RemoveProductEvent event, Emitter<CartState> emit) {
    final items = state.items.where((i) => i.drink.id != event.productId);
    emit(CartState(items.toList()));
  }

  void _onRemoveLine(RemoveLineEvent event, Emitter<CartState> emit) {
    final items = List<CartItem>.of(state.items)..remove(event.item);
    emit(CartState(items));
  }

  void _onChangeQuantity(ChangeQuantityEvent event, Emitter<CartState> emit) {
    final index = state.items.indexOf(event.item);
    if (index == -1 || event.item.quantity + event.delta < 1) return;
    final items = List<CartItem>.of(state.items);
    items[index] = event.item.copyWith(
      quantity: event.item.quantity + event.delta,
    );
    emit(CartState(items));
  }

  // One place saves the cart after add / remove / quantity / clear / UNDO.
  @override
  void onChange(Change<CartState> change) {
    super.onChange(change);
    _prefs?.setString(
      LocalStorage.cartItems,
      jsonEncode(change.nextState.items.map((i) => i.toJson()).toList()),
    );
  }
}
