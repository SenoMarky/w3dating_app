import 'package:dio/dio.dart';
import '../config/api_config.dart';
import 'api_service.dart';

class PaymentService {
  late Dio _dio;
  final ApiService _apiService = ApiService();

  PaymentService() {
    // Initialize Dio with base URL and timeout
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    
    // Add interceptor to include auth token
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add Bearer token if available
          if (_apiService.token != null) {
            options.headers['Authorization'] = 'Bearer ${_apiService.token}';
          }
          return handler.next(options);
        },
      ),
    );
  }

  /// Create payment transaction dan get Snap Token
  Future<Map<String, dynamic>> createPayment({
    required String productType,
    required int amount,
  }) async {
    try {
      final response = await _dio.post(
        '/payment/create',
        data: {
          'product_type': productType,
          'amount': amount,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to create payment: $e');
    }
  }

  /// Get transaction status
  Future<Map<String, dynamic>> getTransactionStatus(String orderId) async {
    try {
      final response = await _dio.get('/payment/$orderId');
      return response.data;
    } catch (e) {
      throw Exception('Failed to get payment status: $e');
    }
  }

  /// Get transaction history
  Future<List<dynamic>> getTransactionHistory() async {
    try {
      final response = await _dio.get('/payment-history');
      return response.data['transactions'] ?? [];
    } catch (e) {
      throw Exception('Failed to get transaction history: $e');
    }
  }

  /// Cancel pending transaction
  Future<void> cancelTransaction(String orderId) async {
    try {
      await _dio.post('/payment/$orderId/cancel');
    } catch (e) {
      throw Exception('Failed to cancel transaction: $e');
    }
  }

  /// Delete transaction from history
  Future<void> deleteTransaction(String orderId) async {
    try {
      await _dio.delete('/payment/$orderId');
    } catch (e) {
      throw Exception('Failed to delete transaction: $e');
    }
  }

  /// Get user subscription status
  Future<Map<String, dynamic>> getSubscriptionStatus() async {
    try {
      final response = await _dio.get('/subscription/my');
      return response.data;
    } catch (e) {
      throw Exception('Failed to get subscription status: $e');
    }
  }
}
