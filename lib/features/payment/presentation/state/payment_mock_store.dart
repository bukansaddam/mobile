import 'package:akar/features/payment/presentation/models/payment_models.dart';
import 'package:flutter/foundation.dart';

// shortcut: in-memory mock store for frontend-only phase, replace with PaymentBloc + Repository when backend API is ready
class PaymentMockStore extends ValueNotifier<List<PaymentTransaction>> {
  PaymentMockStore._() : super(_initialTransactions());

  static final PaymentMockStore instance = PaymentMockStore._();

  int _sequence = 1002;

  static List<PaymentTransaction> _initialTransactions() {
    return [
      PaymentTransaction(
        id: 'TRX-20261204-1001',
        referenceNo: 'REF-88412091',
        serviceType: PaymentServiceType.pulsa,
        title: 'Pulsa Telkomsel',
        targetNumber: '081234567890',
        providerName: 'Telkomsel',
        paymentMethodLabel: 'QRIS',
        amount: 15000,
        adminFee: 0,
        status: PaymentTransactionStatus.sukses,
        createdAt: DateTime(2026, 12, 4, 9, 15),
      ),
    ];
  }

  PaymentTransaction recordCompletedCheckout({
    required PaymentCheckoutDraft draft,
    required PaymentMethodOption method,
  }) {
    final now = DateTime.now();
    final seq = _sequence++;
    final tx = PaymentTransaction(
      id: 'TRX-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$seq',
      referenceNo: 'REF-${now.millisecondsSinceEpoch.toString().substring(5)}',
      serviceType: draft.service.type,
      title: draft.productTitle,
      targetNumber: draft.targetNumber,
      providerName: draft.providerName,
      customerName: draft.customerName,
      period: draft.period,
      paymentMethodLabel: method.title,
      amount: draft.amount,
      adminFee: draft.adminFee,
      status: PaymentTransactionStatus.sukses,
      createdAt: now,
    );
    value = [tx, ...value];
    return tx;
  }

  void reset() => resetForTest();

  void resetForTest() {
    _sequence = 1002;
    value = _initialTransactions();
  }
}
