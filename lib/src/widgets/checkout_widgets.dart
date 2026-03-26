import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/formatters.dart';
import '../models/pos_models.dart';
import '../controllers/payment_controller.dart';
import '../core/i18n.dart';

class NumericKeypad extends StatelessWidget {
  final ValueChanged<String> onKeyPress;

  const NumericKeypad({required this.onKeyPress, super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.count(
          shrinkWrap: true,
          crossAxisCount: 3,
          childAspectRatio: 1.5,
          padding: const EdgeInsets.all(8),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            ...['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', '⌫'].map((key) {
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 1,
                  textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                onPressed: () => onKeyPress(key),
                child: Text(key),
              );
            }),
          ],
        );
      },
    );
  }
}

class CheckoutPanel extends ConsumerWidget {
  final double amount;
  final String orderId;
  final VoidCallback onPaymentSuccess;

  const CheckoutPanel({
    required this.amount, 
    required this.orderId,
    required this.onPaymentSuccess,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentState = ref.watch(paymentProvider);
    final locale = ref.watch(localeProvider);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(PosI18n.get('total', locale: locale), style: const TextStyle(fontSize: 18, color: Colors.grey)),
          const SizedBox(height: 8),
          Text(
            PosFormatters.formatCurrency(amount),
            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.blueAccent),
          ),
          const SizedBox(height: 32),
          if (paymentState.isLoading)
            const CircularProgressIndicator()
          else ...[
             const Text('Choose Payment Method', style: TextStyle(fontWeight: FontWeight.bold)),
             const SizedBox(height: 16),
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
               children: [
                 _paymentMethodButton(context, ref, PaymentMethod.cash, Icons.money_outlined, 'Cash', Colors.green),
                 _paymentMethodButton(context, ref, PaymentMethod.card, Icons.credit_card_outlined, 'Card', Colors.orange),
                 _paymentMethodButton(context, ref, PaymentMethod.qr, Icons.qr_code_2_outlined, 'QR', Colors.purple),
               ],
             ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _paymentMethodButton(BuildContext context, WidgetRef ref, PaymentMethod method, IconData icon, String label, Color color) {
    return Column(
      children: [
        InkWell(
          onTap: () async {
            await ref.read(paymentProvider.notifier).processOrderPayment(method, amount, orderId);
            final result = ref.read(paymentProvider);
            if (result.hasValue && result.value != null) {
              onPaymentSuccess();
            }
          },
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, size: 40, color: color),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
