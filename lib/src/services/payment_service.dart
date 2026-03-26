import '../models/pos_models.dart';
import '../core/exceptions.dart';

abstract class IPaymentStrategy {
  Future<Payment> process(double amount, String orderId);
}

class CashPaymentStrategy implements IPaymentStrategy {
  @override
  Future<Payment> process(double amount, String orderId) async {
    return Payment(
      id: 'CASH-${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      amount: amount,
      method: PaymentMethod.cash,
      timestamp: DateTime.now(),
    );
  }
}

class CardPaymentStrategy implements IPaymentStrategy {
  @override
  Future<Payment> process(double amount, String orderId) async {
    // Integrate with Stripe/Square/etc. here
    return Payment(
      id: 'CARD-${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      amount: amount,
      method: PaymentMethod.card,
      timestamp: DateTime.now(),
      referenceId: 'TX-PLATFORM-123',
    );
  }
}

class QRPaymentStrategy implements IPaymentStrategy {
  @override
  Future<Payment> process(double amount, String orderId) async {
    // Integrate with Payme/Click QR here
    return Payment(
      id: 'QR-${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      amount: amount,
      method: PaymentMethod.qr,
      timestamp: DateTime.now(),
      referenceId: 'TX-PAYME-000',
    );
  }
}

abstract class IPaymentService {
  Future<Payment> processPayment(PaymentMethod method, double amount, String orderId);
  void registerStrategy(PaymentMethod method, IPaymentStrategy strategy);
  Future<void> refundPayment(String paymentId);
}

class PaymentService implements IPaymentService {
  final Map<PaymentMethod, IPaymentStrategy> _strategies = {
    PaymentMethod.cash: CashPaymentStrategy(),
    PaymentMethod.card: CardPaymentStrategy(),
    PaymentMethod.qr: QRPaymentStrategy(),
  };

  @override
  void registerStrategy(PaymentMethod method, IPaymentStrategy strategy) {
    _strategies[method] = strategy;
  }

  @override
  Future<Payment> processPayment(PaymentMethod method, double amount, String orderId) async {
    final strategy = _strategies[method];
    if (strategy == null) {
      throw PaymentException('No payment strategy registered for $method');
    }
    try {
      return await strategy.process(amount, orderId);
    } catch (e) {
      throw PaymentException('Payment failed via $method: $e');
    }
  }

  @override
  Future<void> refundPayment(String paymentId) async {
    // Implement global refund logic or delegate to strategies
  }
}
