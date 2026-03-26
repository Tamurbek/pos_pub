import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/pos_models.dart';
import '../controllers/cart_controller.dart';
import '../core/formatters.dart';

class ProductCard extends ConsumerWidget {
  final Product product;

  const ProductCard({required this.product, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () {
        ref.read(cartProvider.notifier).addItem(product);
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: product.imageUrl != null 
                  ? Image.network(product.imageUrl!, fit: BoxFit.cover, width: double.infinity)
                  : Container(
                      color: Colors.grey[200],
                      height: double.infinity,
                      width: double.infinity,
                      child: const Icon(Icons.inventory_2, size: 40, color: Colors.grey),
                    ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    PosFormatters.formatCurrency(product.price),
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CartView extends ConsumerWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartProvider);

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Current Cart',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: cartState.items.isEmpty 
          ? const Center(child: Text('Cart is empty', style: TextStyle(color: Colors.grey)))
          : ListView.separated(
              itemCount: cartState.items.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = cartState.items[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    '${item.quantity} x ${PosFormatters.formatCurrency(item.product.price)}'
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                        onPressed: () => ref.read(cartProvider.notifier).updateQuantity(item.product.id, item.quantity - 1),
                      ),
                      Text('${item.quantity}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                        onPressed: () => ref.read(cartProvider.notifier).addItem(item.product),
                      ),
                    ],
                  ),
                );
              },
            ),
        ),
        _buildSummary(context, cartState),
      ],
    );
  }

  Widget _buildSummary(BuildContext context, CartState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))
        ],
      ),
      child: Column(
        children: [
          _summaryRow('Subtotal', PosFormatters.formatCurrency(state.subtotal)),
          _summaryRow('Tax (${(state.taxRate * 100).toInt()}%)', PosFormatters.formatCurrency(state.taxAmount)),
          if (state.globalDiscount != null) 
            _summaryRow('Discount', '- ${PosFormatters.formatCurrency(state.globalDiscount!.value)}', isDiscount: true),
          const Divider(height: 24),
          _summaryRow('TOTAL', PosFormatters.formatCurrency(state.grandTotal), isTotal: true),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isTotal = false, bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(
            fontSize: isTotal ? 20 : 16,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.normal,
            color: isDiscount ? Colors.red : Colors.black87,
          )),
          Text(value, style: TextStyle(
            fontSize: isTotal ? 22 : 16,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.bold,
            color: isDiscount ? Colors.red : (isTotal ? Colors.blue : Colors.black),
          )),
        ],
      ),
    );
  }
}
