# POS Pub (Point of Sale Package for Flutter)

A production-ready, highly customizable Flutter package for building professional Point of Sale (POS) systems. Built with clean architecture, offline-first support, and seamless printer integration.

## 🚀 Key Features

*   **📦 Product Management**: Full CRUD support for products with categories, barcodes, and pricing.
*   **🛒 Advanced Cart System**: Add/remove items, update quantities, support for item-level and global discounts.
*   **💾 Offline-First**: Built-in SQLite storage via `sqflite` for reliable operation without internet.
*   **🖨️ Printer Support**: Integrated ESC/POS command generation for thermal printers (Bluetooth, USB, Network).
*   **💳 Payment Handling**: Extensible payment service interface supporting Cash, Card, and QR payments.
*   **🧾 Receipt Generation**: Formatted receipts with store branding, QR codes, and summary tables.
*   **🛠️ State Management**: Powered by Riverpod for reactive and predictable POS state.
*   **🎨 Premium UI Widgets**: Pre-built, reusable components like `ProductCard`, `CartView`, `NumericKeypad`, and `CheckoutPanel`.

## 📦 Installation

Add `pos_pub` to your `pubspec.yaml`:

```yaml
dependencies:
  pos_pub: ^1.0.0
  flutter_riverpod: ^2.5.1
```

## 🛠️ Quick Start

### 1. Initialize State Protection

Wrap your application with `ProviderScope`:

```dart
void main() {
  runApp(const ProviderScope(child: MyApp()));
}
```

### 2. Basic POS UI Integration

```dart
import 'package:pos_pub/pos_pub.dart';

class MyPosScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Row(
        children: [
          // Left: Product Grid
          Expanded(
            flex: 6,
            child: Consumer(builder: (context, ref, _) {
              final products = ref.watch(productProvider);
              return products.when(
                data: (list) => GridView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) => ProductCard(product: list[i]),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
                ),
                loading: () => CircularProgressIndicator(),
                error: (e, _) => Text('Error: $e'),
              );
            }),
          ),
          // Right: Cart View
          Expanded(
            flex: 4,
            child: CartView(),
          ),
        ],
      ),
    );
  }
}
```

## 🖨️ Printer Integration

```dart
final printer = PrinterService();
final order = Order(...);
final bytes = await printer.generateReceipt(order, storeName: 'MY COOL CAFE');
await printer.printToBluetooth(bytes, 'BT:ADDR:00:11:22');
```

## 🏗️ Architecture

The package follows Clean Architecture principles:
- **Core**: Common utilities, exceptions, and formatters.
- **Models**: Immutable data classes using `equatable`.
- **Services**: Abstracted storage, printer, and payment services.
- **Controllers**: Riverpod Notifiers for reactive state management.
- **Widgets**: Atomic design based reusable UI components.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
