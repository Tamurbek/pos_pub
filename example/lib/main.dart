import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_pub/pos_pub.dart';
import 'package:uuid/uuid.dart';

void main() {
  runApp(const ProviderScope(child: PosApp()));
}

class PosApp extends StatelessWidget {
  const PosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS Pro Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.blue,
        primaryColor: const Color(0xFF0061A4),
        scaffoldBackgroundColor: const Color(0xFFF4F7F9),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
      ),
      home: const PosHomeScreen(),
    );
  }
}

class PosHomeScreen extends ConsumerStatefulWidget {
  const PosHomeScreen({super.key});

  @override
  ConsumerState<PosHomeScreen> createState() => _PosHomeScreenState();
}

class _PosHomeScreenState extends ConsumerState<PosHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _seedData();
  }

  Future<void> _seedData() async {
    // Adding some dummy products if database is empty
    final products = await ref.read(productProvider.future);
    if (products.isEmpty) {
      final notifier = ref.read(productProvider.notifier);
      await notifier.addProduct(const Product(id: '1', name: 'Premium Coffee', price: 4.5, barcode: '001', imageUrl: 'https://images.unsplash.com/photo-1541167760496-162955ed8a9f?w=400'));
      await notifier.addProduct(const Product(id: '2', name: 'Fresh Croissant', price: 3.2, barcode: '002', imageUrl: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400'));
      await notifier.addProduct(const Product(id: '3', name: 'Sandwich Special', price: 8.9, barcode: '003', imageUrl: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=400'));
      await notifier.addProduct(const Product(id: '4', name: 'Organic Salad', price: 12.00, barcode: '004', imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400'));
      await notifier.addProduct(const Product(id: '5', name: 'Fruit Smoothie', price: 6.5, barcode: '005', imageUrl: 'https://images.unsplash.com/photo-1532152275332-9cb562445172?w=400'));
      await notifier.addProduct(const Product(id: '6', name: 'Blueberry Muffin', price: 3.5, barcode: '006', imageUrl: 'https://images.unsplash.com/photo-1533134242443-d4fd215305ad?w=400'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productProvider);
    final cartState = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('☕ POS PRO SYSTEM', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0061A4))),
        actions: [
          _buildLanguageSwitcher(),
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          // Left Side: Product Grid
          Expanded(
            flex: 6,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: PosI18n.get('search_placeholder', locale: ref.watch(localeProvider)),
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    onChanged: (val) => ref.read(productProvider.notifier).searchProducts(val),
                  ),
                ),
                Expanded(
                  child: productsState.when(
                    data: (products) => GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 0.85,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) => ProductCard(product: products[index]),
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, s) => Center(child: Text('Error: $e')),
                  ),
                ),
              ],
            ),
          ),
          
          // Right Side: Cart Summary
          Expanded(
            flex: 4,
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
              ),
              child: Column(
                children: [
                   const Expanded(child: CartView()),
                   Padding(
                     padding: const EdgeInsets.all(20.0),
                     child: SizedBox(
                       width: double.infinity,
                       height: 60,
                       child: PosButton(
                         text: PosI18n.get('checkout', locale: ref.watch(localeProvider)).toUpperCase(),
                         icon: Icons.payments_outlined,
                         onPressed: () => _showCheckout(context, cartState.grandTotal),
                       ),
                     ),
                   ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSwitcher() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      onSelected: (val) => ref.read(localeProvider.notifier).state = val,
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'en', child: Text('English')),
        const PopupMenuItem(value: 'uz', child: Text('O\'zbekcha')),
        const PopupMenuItem(value: 'ru', child: Text('Русский')),
      ],
    );
  }

  void _showCheckout(BuildContext context, double amount) {
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(PosI18n.get('empty_cart', locale: ref.read(localeProvider)))));
      return;
    }
    
    final orderId = const Uuid().v4();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CheckoutPanel(
        amount: amount,
        orderId: orderId,
        onPaymentSuccess: () async {
          final order = Order(
            id: orderId,
            items: ref.read(cartProvider).items,
            createdAt: DateTime.now(),
            totalAmount: amount,
            taxAmount: ref.read(cartProvider).taxAmount,
            discountAmount: ref.read(cartProvider).globalDiscount?.value ?? 0.0,
            status: PaymentStatus.completed,
          );
          
          await ref.read(storageProvider).saveOrder(order);
          final printer = PrinterService();
          final bytes = await printer.generateReceipt(order, storeName: 'POS PRO COFFEE SHOP');
          await printer.printToBluetooth(bytes, 'BT-ADDR-DEMO');
          
          if (!context.mounted) return;
          Navigator.pop(context);
          ref.read(cartProvider.notifier).clearCart();
          
          if (!context.mounted) return;
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(PosI18n.get('payment_success', locale: ref.read(localeProvider))),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle_outline, color: Colors.green, size: 80),
                  const SizedBox(height: 16),
                  Text(PosI18n.get('receipt_sent', locale: ref.read(localeProvider))),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))
              ],
            ),
          );
        },
      ),
    );
  }
}
