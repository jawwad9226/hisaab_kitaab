import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hisaab_kitaab/viewmodels/transaction_viewmodel.dart';
import 'package:hisaab_kitaab/config/theme.dart';
import 'package:hisaab_kitaab/views/transactions/add_transaction_screen.dart';
import 'package:intl/intl.dart';

class TransactionListScreen extends StatefulWidget {
  final int partyId;

  const TransactionListScreen({
    Key? key,
    required this.partyId,
  }) : super(key: key);

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  String _selectedFilter = 'all'; // all, credit, payment

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionViewModel>().loadTransactionsByParty(widget.partyId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
      ),
      body: Column(
        children: [
          // Filter Tabs
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Credit', 'credit'),
                const SizedBox(width: 8),
                _buildFilterChip('Payment', 'payment'),
              ],
            ),
          ),
          // Transactions List
          Expanded(
            child: Consumer<TransactionViewModel>(
              builder: (context, txnVM, _) {
                // Loading state
                if (txnVM.isLoading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          'Loading transactions...',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }

                var transactions = txnVM.partyTransactions;

                // Filter by type
                if (_selectedFilter == 'credit') {
                  transactions = transactions.where((t) => t.type == 'credit').toList();
                } else if (_selectedFilter == 'payment') {
                  transactions = transactions.where((t) => t.type == 'payment').toList();
                }

                // Empty state
                if (transactions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _selectedFilter == 'all'
                              ? 'No transactions yet'
                              : 'No ${_selectedFilter} transactions',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap the + button to add a transaction',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final txn = transactions[index];
                    final isCredit = txn.type == 'credit';
                    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isCredit
                                ? AppTheme.debtColor.withOpacity(0.1)
                                : AppTheme.creditColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            isCredit ? Icons.arrow_upward : Icons.arrow_downward,
                            color: isCredit ? AppTheme.debtColor : AppTheme.creditColor,
                          ),
                        ),
                        title: Text(
                          isCredit ? 'Credit' : 'Payment',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              dateFormat.format(txn.date),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            if (txn.description != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                txn.description!,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontStyle: FontStyle.italic,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${txn.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isCredit
                                    ? AppTheme.debtColor
                                    : AppTheme.creditColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (txn.balanceAfter != null)
                              Text(
                                'Bal: ₹${txn.balanceAfter!.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                          ],
                        ),
                        onTap: () {
                          _showTransactionDetails(context, txn);
                        },
                        onLongPress: () {
                          _showTransactionMenu(context, txn);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showTransactionTypeDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    return FilterChip(
      label: Text(label),
      selected: _selectedFilter == value,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = value;
        });
      },
    );
  }

  void _showTransactionTypeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Transaction'),
        content: const Text('What type of transaction?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToAddTransaction('credit');
            },
            child: const Text('Credit (Udhaar)'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToAddTransaction('payment');
            },
            child: const Text('Payment'),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToEditTransaction(dynamic txn) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(
          partyId: widget.partyId,
          transaction: txn,
          transactionType: txn.type,
        ),
      ),
    );

    // If transaction was updated successfully, refresh the list
    if (result == true) {
      context.read<TransactionViewModel>().loadTransactionsByParty(widget.partyId);
    }
  }

  Future<void> _navigateToAddTransaction(String type) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(
          partyId: widget.partyId,
          transactionType: type,
        ),
      ),
    );

    // If transaction was added successfully, refresh the list
    if (result == true) {
      context.read<TransactionViewModel>().loadTransactionsByParty(widget.partyId);
    }
  }

  void _showTransactionDetails(BuildContext context, dynamic txn) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(txn.type == 'credit' ? 'Credit Details' : 'Payment Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow('Type', txn.type == 'credit' ? 'Credit' : 'Payment'),
              _detailRow('Amount', '₹${txn.amount}'),
              _detailRow('Date', txn.date.toString().split(' ')[0]),
              if (txn.paymentMethod != null)
                _detailRow('Payment Method', txn.paymentMethod),
              if (txn.description != null) _detailRow('Description', txn.description),
              if (txn.balanceAfter != null)
                _detailRow('Balance After', '₹${txn.balanceAfter}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(value),
        ],
      ),
    );
  }

  void _showTransactionMenu(BuildContext context, dynamic txn) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                _navigateToEditTransaction(txn);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(context, txn);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, dynamic txn) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<TransactionViewModel>().deleteTransaction(txn.id);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
