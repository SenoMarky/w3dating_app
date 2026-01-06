import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../providers/payment_provider.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _isLoadingPayment = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<PaymentProvider>().fetchTransactionHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('W3Dating Premium'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Column(
                  children: [
                    Text(
                      'Upgrade to Premium',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Get unlimited access and exclusive features',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // PLUS Plan
              _buildPlanCard(
                context,
                planName: 'PLUS',
                price: 99000,
                gradient: const LinearGradient(
                  colors: [Color.fromARGB(255, 255, 63, 128), Color.fromARGB(255, 255, 138, 184)],
                ),
                features: [
                  ('Unlimited Likes', true),
                  ('See Who Likes You', false),
                  ('Priority Likes', false),
                  ('Unlimited Rewinds', true),
                  ('1 Free Boost per month', false),
                  ('5 Free Super Likes per week', false),
                  ('Message Before Matching', false),
                  ('Passport', true),
                  ('Hide Ads', true),
                ],
              ),
              const SizedBox(height: 16),

              // GOLD Plan (Most Popular)
              _buildPlanCard(
                context,
                planName: 'GOLD',
                price: 199000,
                isMostPopular: true,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFB347), Color(0xFFFFCC33)],
                ),
                features: [
                  ('Unlimited Likes', true),
                  ('See Who Likes You', true),
                  ('Priority Likes', false),
                  ('Unlimited Rewinds', true),
                  ('1 Free Boost per month', true),
                  ('5 Free Super Likes per week', true),
                  ('Message Before Matching', false),
                  ('Passport', true),
                  ('Top Picks', true),
                  ('Hide Ads', true),
                ],
              ),
              const SizedBox(height: 16),

              // PLATINUM Plan
              _buildPlanCard(
                context,
                planName: 'PLATINUM',
                price: 299000,
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A1A1A), Color(0xFF4A4A4A)],
                ),
                features: [
                  ('Unlimited Likes', true),
                  ('See Who Likes You', true),
                  ('Priority Likes', true),
                  ('Unlimited Rewinds', true),
                  ('Free Boosts', true),
                  ('Unlimited Super Likes', true),
                  ('Message Before Matching', true),
                  ('Passport', true),
                  ('Top Picks', true),
                  ('Priority Support', true),
                  ('Hide Ads', true),
                ],
              ),
              const SizedBox(height: 32),

              // Transaction History
              if (context.watch<PaymentProvider>().transactionHistory.isNotEmpty)
                _buildTransactionHistory(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(
    BuildContext context, {
    required String planName,
    required int price,
    required LinearGradient gradient,
    required List<(String, bool)> features,
    bool isMostPopular = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade400,
          width: 1,
        ),
        color: Colors.grey.shade300,
      ),
      child: Stack(
        children: [
          // Most Popular Badge
          if (isMostPopular)
            Positioned(
              top: 0,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.blue.shade600,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'POPULAR',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with gradient card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'W3Dating App',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          planName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Price
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'Rp ${_formatPrice(price)}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '/30 days',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Features
                ...features.map((feature) {
                  final (title, enabled) = feature;
                  return _featureRow(
                    context,
                    title,
                    enabled,
                  );
                }),
                const SizedBox(height: 20),

                // Buy Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoadingPayment
                        ? null
                        : () => _handlePayment(
                              context,
                              planName.toLowerCase(),
                              price,
                            ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      elevation: 6,
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Center(
                        child: _isLoadingPayment
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(Colors.white),
                                ),
                              )
                            : Text(
                                'Subscribe Now',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureRow(BuildContext context, String title, bool enabled) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            enabled ? Icons.check_circle : Icons.lock_outline,
            color: enabled ? Colors.green : Colors.grey.shade400,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: enabled ? Colors.black87 : Colors.grey.shade500,
                fontSize: 14,
                fontWeight: enabled ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionHistory(BuildContext context) {
    final provider = context.watch<PaymentProvider>();
    final transactions = provider.transactionHistory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment History',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ...transactions.map((transaction) {
          return _buildTransactionCard(context, transaction);
        }),
      ],
    );
  }

  Widget _buildTransactionCard(BuildContext context, dynamic transaction) {
    final status = transaction['status'] ?? 'unknown';
    final amount = transaction['amount'] ?? 0;
    final productType = transaction['product_type'] ?? 'unknown';
    final createdAt = transaction['created_at'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${productType[0].toUpperCase()}${productType.substring(1)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                createdAt,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Delete icon
                  GestureDetector(
                    onTap: () => _deleteTransaction(context, transaction['order_id']),
                    child: Icon(
                      Icons.delete_outline,
                      color: Colors.grey.shade600,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Cancel icon for pending
                  if (status == 'pending')
                    GestureDetector(
                      onTap: () => _cancelPayment(context, transaction['order_id']),
                      child: Icon(
                        Icons.close,
                        color: Colors.red.shade600,
                        size: 18,
                      ),
                    ),
                  if (status == 'pending') const SizedBox(width: 8),
                  Text(
                    'Rp ${_formatPrice(amount)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getStatusColor(status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _getStatusLabel(status),
                  style: TextStyle(
                    color: _getStatusColor(status),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  Future<void> _cancelPayment(BuildContext context, String orderId) async {
    final provider = context.read<PaymentProvider>();
    
    try {
      await provider.paymentService.cancelTransaction(orderId);
      
      if (mounted) {
        _showSuccessDialog(context, 'Payment Cancelled');
        await provider.fetchTransactionHistory();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'settlement':
        return 'Success';
      case 'pending':
        return 'Pending';
      case 'expire':
        return 'Expired';
      case 'cancel':
        return 'Cancelled';
      case 'deny':
        return 'Denied';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'settlement':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'expire':
      case 'cancel':
      case 'deny':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _handlePayment(BuildContext context, String productType, int amount) async {
    final provider = context.read<PaymentProvider>();

    setState(() => _isLoadingPayment = true);

    try {
      final paymentData = await provider.paymentService.createPayment(
        productType: productType,
        amount: amount,
      );

      if (!mounted) {
        setState(() => _isLoadingPayment = false);
        return;
      }

      String snapToken = paymentData['snap_token'];
      String orderId = paymentData['order_id'];

      // Open Snap payment gateway in WebView
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => SnapPaymentWebView(
            snapToken: snapToken,
            orderId: orderId,
          ),
        ),
      );

      if (!mounted) {
        setState(() => _isLoadingPayment = false);
        return;
      }

      // After closing webview, check payment status
      await Future.delayed(const Duration(seconds: 1));
      final status = await provider.paymentService.getTransactionStatus(orderId);

      if (mounted) {
        setState(() => _isLoadingPayment = false);

        if (status['status'] == 'settlement') {
          _showSuccessDialog(context, 'Payment Successful!');
          await provider.fetchTransactionHistory();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment status: ${status['status']}'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingPayment = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteTransaction(BuildContext context, String orderId) async {
    final provider = context.read<PaymentProvider>();
    
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure you want to delete this transaction from history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              
              try {
                await provider.deleteTransaction(orderId);
                
                if (mounted) {
                  _showSuccessDialog(context, 'Transaction Deleted');
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: Text(
              'Delete',
              style: TextStyle(color: Colors.red.shade600),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                color: Colors.green.shade600,
                size: 35,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );

    // Auto close dialog after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        try {
          Navigator.of(context).pop();
        } catch (e) {
          // Dialog already closed, ignore
        }
      }
    });
  }
}

/// Snap Payment WebView Widget
class SnapPaymentWebView extends StatefulWidget {
  final String snapToken;
  final String orderId;

  const SnapPaymentWebView({
    super.key,
    required this.snapToken,
    required this.orderId,
  });

  @override
  State<SnapPaymentWebView> createState() => _SnapPaymentWebViewState();
}

class _SnapPaymentWebViewState extends State<SnapPaymentWebView> {
  late WebViewController _webViewController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() => _isLoading = true);

            // Check if payment completed
            if (url.contains('status_code=200') || url.contains('transaction_status=settlement')) {
              Navigator.pop(context);
            }
          },
          onPageFinished: (String url) {
            setState(() => _isLoading = false);
          },
          onWebResourceError: (WebResourceError error) {
            setState(() => _isLoading = false);
          },
        ),
      )
      ..loadRequest(
        Uri.parse('https://app.sandbox.midtrans.com/snap/v2/vtweb/${widget.snapToken}'),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        elevation: 0,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _webViewController),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
