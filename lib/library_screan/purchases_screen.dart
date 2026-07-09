import 'package:flutter/material.dart';
import '../../models/order.dart';
import '../../services/payment_service.dart';
import '../../widgets/state_widgets.dart';

class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  final _paymentService = PaymentService();
  List<Order> _orders = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _orders = await _paymentService.purchaseHistory();
    } catch (_) {
      _error = 'Could not load your purchase history.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'paid':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'refunded':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Purchases')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const LoadingView()
            : _error != null
                ? ErrorView(message: _error!, onRetry: _load)
                : _orders.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          EmptyView(message: 'No purchases yet.', icon: Icons.receipt_long_outlined),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _orders.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (_, i) {
                          final order = _orders[i];
                          return ListTile(
                            leading: order.bookCoverUrl != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image.network(order.bookCoverUrl!, width: 40, height: 56, fit: BoxFit.cover),
                                  )
                                : const Icon(Icons.menu_book),
                            title: Text(order.bookTitle),
                            subtitle: Text('${order.amount.toStringAsFixed(2)} ${order.currency} · ${order.createdAt.toLocal().toString().split(' ').first}'),
                            trailing: Chip(
                              label: Text(order.status),
                              backgroundColor: _statusColor(order.status).withOpacity(0.15),
                              labelStyle: TextStyle(color: _statusColor(order.status)),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
