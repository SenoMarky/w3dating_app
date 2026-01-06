import 'package:flutter/material.dart';
import '../services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  late final PaymentService paymentService;

  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _currentTransaction;
  List<dynamic> _transactionHistory = [];

  PaymentProvider() {
    paymentService = PaymentService();
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get currentTransaction => _currentTransaction;
  List<dynamic> get transactionHistory => _transactionHistory;

  /// Create payment dan open payment gateway via webview
  Future<bool> startPayment({
    required String productType,
    required int amount,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 1. Create transaction di backend
      final paymentData = await paymentService.createPayment(
        productType: productType,
        amount: amount,
      );

      _currentTransaction = paymentData;
      
      // 2. Return snap token - UI akan handle opening payment gateway
      // dengan webview atau native SDK menggunakan snap token ini
      
      // 3. Poll status setelah 3 detik
      await Future.delayed(Duration(seconds: 3));
      final status = await paymentService.getTransactionStatus(
        paymentData['order_id'],
      );

      if (status['status'] == 'settlement') {
        _error = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else if (status['status'] == 'pending') {
        _error = 'Payment pending - please wait for confirmation';
      } else {
        _error = 'Payment failed or cancelled: ${status['status']}';
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Get transaction history
  Future<void> fetchTransactionHistory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _transactionHistory = await paymentService.getTransactionHistory();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cancel pending transaction
  Future<bool> cancelTransaction(String orderId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await paymentService.cancelTransaction(orderId);
      await fetchTransactionHistory();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Delete transaction from history
  Future<bool> deleteTransaction(String orderId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await paymentService.deleteTransaction(orderId);
      await fetchTransactionHistory();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Refresh transaction status
  Future<void> refreshTransactionStatus(String orderId) async {
    try {
      final status = await paymentService.getTransactionStatus(orderId);
      if (_currentTransaction != null) {
        _currentTransaction!['status'] = status['status'];
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearCurrentTransaction() {
    _currentTransaction = null;
    notifyListeners();
  }
}
