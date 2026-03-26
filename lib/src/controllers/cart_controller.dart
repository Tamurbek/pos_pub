import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/pos_models.dart';

class CartState {
  final List<CartItem> items;
  final double taxRate;
  final Discount? globalDiscount;

  const CartState({
    required this.items,
    this.taxRate = 0.05, // default 5% tax
    this.globalDiscount,
  });

  CartState copyWith({
    List<CartItem>? items,
    double? taxRate,
    Discount? globalDiscount,
  }) {
    return CartState(
      items: items ?? this.items,
      taxRate: taxRate ?? this.taxRate,
      globalDiscount: globalDiscount ?? this.globalDiscount,
    );
  }

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.total);

  double get taxAmount {
    // Basic tax calculation on subtotal after general items' individual discounts.
    return subtotal * taxRate;
  }

  double get grandTotal {
    double total = subtotal + taxAmount;
    if (globalDiscount != null) {
      if (globalDiscount!.type == DiscountType.percentage) {
        total -= (total * globalDiscount!.value / 100);
      } else {
        total -= globalDiscount!.value;
      }
    }
    return total > 0 ? total : 0;
  }
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(const CartState(items: []));

  void addItem(Product product) {
    final existingIndex = state.items.indexWhere((item) => item.product.id == product.id);
    if (existingIndex != -1) {
      final updatedItems = List<CartItem>.from(state.items);
      updatedItems[existingIndex] = updatedItems[existingIndex].copyWith(
        quantity: updatedItems[existingIndex].quantity + 1,
      );
      state = state.copyWith(items: updatedItems);
    } else {
      state = state.copyWith(items: [...state.items, CartItem(product: product)]);
    }
  }

  void removeItem(String productId) {
    state = state.copyWith(
      items: state.items.where((item) => item.product.id != productId).toList(),
    );
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }
    final updatedItems = state.items.map((item) {
      if (item.product.id == productId) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();
    state = state.copyWith(items: updatedItems);
  }

  void clearCart() {
    state = state.copyWith(items: []);
  }

  void setGlobalDiscount(Discount? discount) {
    state = state.copyWith(globalDiscount: discount);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});
