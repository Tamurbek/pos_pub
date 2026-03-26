import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/pos_models.dart';
import '../services/payment_service.dart';

final paymentServiceProvider = Provider<IPaymentService>((ref) {
  return PaymentService();
});

class PaymentNotifier extends StateNotifier<AsyncValue<Payment?>> {
  final IPaymentService _paymentService;

  PaymentNotifier(this._paymentService) : super(const AsyncValue.data(null));

  Future<void> processOrderPayment(PaymentMethod method, double amount, String orderId) async {
    state = const AsyncValue.loading();
    try {
      final payment = await _paymentService.processPayment(method, amount, orderId);
      state = AsyncValue.data(payment);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

final paymentProvider = StateNotifierProvider<PaymentNotifier, AsyncValue<Payment?>>((ref) {
  final service = ref.watch(paymentServiceProvider);
  return PaymentNotifier(service);
});
