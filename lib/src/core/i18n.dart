import 'package:flutter_riverpod/flutter_riverpod.dart';

class PosI18n {
  static const languages = ['en', 'uz', 'ru'];

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'add_item': 'Add Item',
      'cart': 'Cart',
      'checkout': 'Checkout',
      'total': 'Total',
      'payment_processing': 'Payment Processing...',
      'payment_success': 'Payment Successful',
      'receipt_sent': 'Receipt has been sent to printer.',
      'error': 'Error',
      'processing': 'Processing...',
      'search_placeholder': 'Search products or scan barcode...',
      'empty_cart': 'Cart is empty',
      'subtotal': 'Subtotal',
      'tax': 'Tax',
      'discount': 'Discount',
    },
    'uz': {
      'add_item': 'Mahsulot qo\'shish',
      'cart': 'Savat',
      'checkout': 'To\'lovga o\'tish',
      'total': 'Jami',
      'payment_processing': 'To\'lov jarayoni...',
      'payment_success': 'To\'lov muvaffaqiyatli',
      'receipt_sent': 'Chek printerga yuborildi.',
      'error': 'Xato',
      'processing': 'Jarayonda...',
      'search_placeholder': 'Mahsulot qidirish yoki shtrix kod...',
      'empty_cart': 'Savat bo\'sh',
      'subtotal': 'Oraliq summa',
      'tax': 'Soliq',
      'discount': 'Chegirma',
    },
     'ru': {
      'add_item': 'Добавить товар',
      'cart': 'Корзина',
      'checkout': 'Оформить заказ',
      'total': 'Итого',
      'payment_processing': 'Обработка платежа...',
      'payment_success': 'Платеж успешно проведен',
      'receipt_sent': 'Чек отправлен на принтер.',
      'error': 'Ошибка',
      'processing': 'В процессе...',
      'search_placeholder': 'Поиск товаров или штрих-код...',
      'empty_cart': 'Корзина пуста',
      'subtotal': 'Подытог',
      'tax': 'Налог',
      'discount': 'Скидка',
    },
  };

  static String get(String key, {String locale = 'en'}) {
    return _localizedValues[locale]?[key] ?? key;
  }
}

// Simple provider for active locale

final localeProvider = StateProvider<String>((ref) => 'en');
