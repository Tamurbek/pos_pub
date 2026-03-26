import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String name;
  final double price;
  final String barcode;
  final String? categoryId;
  final String? imageUrl;
  final bool isTaxable;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.barcode,
    this.categoryId,
    this.imageUrl,
    this.isTaxable = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'barcode': barcode,
      'categoryId': categoryId,
      'imageUrl': imageUrl,
      'isTaxable': isTaxable ? 1 : 0,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      price: map['price']?.toDouble() ?? 0.0,
      barcode: map['barcode'],
      categoryId: map['categoryId'],
      imageUrl: map['imageUrl'],
      isTaxable: map['isTaxable'] == 1,
    );
  }

  @override
  List<Object?> get props => [id, name, price, barcode, categoryId, imageUrl, isTaxable];
}

class CartItem extends Equatable {
  final Product product;
  final int quantity;
  final List<Discount>? discounts;

  const CartItem({
    required this.product,
    this.quantity = 1,
    this.discounts,
  });

  double get subtotal => product.price * quantity;
  
  double get discountAmount {
    double totalDiscount = 0;
    if (discounts != null) {
      for (var d in discounts!) {
        if (d.type == DiscountType.percentage) {
          totalDiscount += (subtotal * d.value / 100);
        } else {
          totalDiscount += d.value;
        }
      }
    }
    return totalDiscount;
  }

  double get total => subtotal - discountAmount;

  CartItem copyWith({int? quantity, List<Discount>? discounts}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
      discounts: discounts ?? this.discounts,
    );
  }

  @override
  List<Object?> get props => [product, quantity, discounts];
}

enum DiscountType { percentage, fixed }

class Discount extends Equatable {
  final String name;
  final double value;
  final DiscountType type;

  const Discount({
    required this.name,
    required this.value,
    required this.type,
  });

  @override
  List<Object?> get props => [name, value, type];
}

class Order extends Equatable {
  final String id;
  final List<CartItem> items;
  final DateTime createdAt;
  final double totalAmount;
  final double taxAmount;
  final double discountAmount;
  final PaymentStatus status;
  final String? customerId;

  const Order({
    required this.id,
    required this.items,
    required this.createdAt,
    required this.totalAmount,
    required this.taxAmount,
    required this.discountAmount,
    required this.status,
    this.customerId,
  });

  @override
  List<Object?> get props => [id, items, createdAt, totalAmount, taxAmount, discountAmount, status, customerId];
}

enum PaymentStatus { pending, completed, failed, cancelled }

enum PaymentMethod { cash, card, qr, other }

class Payment extends Equatable {
  final String id;
  final String orderId;
  final double amount;
  final PaymentMethod method;
  final DateTime timestamp;
  final String? referenceId;

  const Payment({
    required this.id,
    required this.orderId,
    required this.amount,
    required this.method,
    required this.timestamp,
    this.referenceId,
  });

  @override
  List<Object?> get props => [id, orderId, amount, method, timestamp, referenceId];
}
