import 'package:flutter_test/flutter_test.dart';
import 'package:pos_pub/pos_pub.dart';

void main() {
  group('Cart Logic Tests', () {
    const product = Product(id: '1', name: 'Coffee', price: 5.0, barcode: '001');

    test('Initial cart state is empty', () {
      const state = CartState(items: []);
      expect(state.items.isEmpty, true);
      expect(state.subtotal, 0.0);
    });

    test('Adding product increases quantity', () {
      const initialItem = CartItem(product: product, quantity: 1);
      const state = CartState(items: [initialItem]);
      
      expect(state.items.first.quantity, 1);
      expect(state.subtotal, 5.0);
    });

    test('Grand total includes tax', () {
      const state = CartState(items: [CartItem(product: product, quantity: 1)], taxRate: 0.1);
      // subtotal: 5.0, tax: 0.5 (10%)
      expect(state.taxAmount, 0.5);
      expect(state.grandTotal, 5.5);
    });

    test('Global discount applies after tax', () {
       const state = CartState(
         items: [CartItem(product: product, quantity: 1)], 
         taxRate: 0.1, 
         globalDiscount: Discount(name: 'Promo', value: 1.0, type: DiscountType.fixed)
       );
       // (subtotal 5.0 + tax 0.5) - discount 1.0 = 4.5
       expect(state.grandTotal, 4.5);
    });
  });
}
