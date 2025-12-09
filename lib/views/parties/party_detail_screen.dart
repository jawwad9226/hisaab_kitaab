import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hisaab_kitaab/models/party.dart';
import 'package:hisaab_kitaab/viewmodels/party_viewmodel.dart';
import 'package:hisaab_kitaab/viewmodels/transaction_viewmodel.dart';
import 'package:hisaab_kitaab/config/theme.dart';
import 'package:hisaab_kitaab/views/transactions/transaction_list_screen.dart';
import 'package:hisaab_kitaab/views/transactions/add_transaction_screen.dart';
import 'package:hisaab_kitaab/services/pdf_service.dart';
import 'package:url_launcher/url_launcher.dart';

class PartyDetailScreen extends StatefulWidget {
  final int partyId;

  const PartyDetailScreen({
    Key? key,
    required this.partyId,
  }) : super(key: key);

  @override
  State<PartyDetailScreen> createState() => _PartyDetailScreenState();
}

class _PartyDetailScreenState extends State<PartyDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PartyViewModel>().selectParty(widget.partyId);
      context.read<TransactionViewModel>().loadTransactionsByParty(widget.partyId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Party Details'),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'edit') {
                // TODO: Navigate to edit party
              } else if (value == 'delete') {
                _showDeleteDialog();
              }
            },
          ),
        ],
      ),
      body: Consumer<PartyViewModel>(
        builder: (context, partyVM, _) {
          final party = partyVM.selectedParty;
          if (party == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Party Header
              _buildPartyHeader(context, party),
              
              // Tabs
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Transactions'),
                  Tab(text: 'Summary'),
                ],
              ),
              
              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildTransactionsTab(context),
                    _buildSummaryTab(context, party),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddTransactionDialog();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildPartyHeader(BuildContext context, Party party) {
    return Consumer<TransactionViewModel>(
      builder: (context, txnVM, _) {
        double balance = 0;
        for (var txn in txnVM.partyTransactions) {
          if (txn.type == 'credit') {
            balance += txn.amount;
          } else {
            balance -= txn.amount;
          }
        }

        final color = balance > 0
            ? AppTheme.debtColor
            : balance < 0
                ? AppTheme.creditColor
                : Colors.grey;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            border: Border(
              bottom: BorderSide(color: color.withOpacity(0.3)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          party.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        if (party.businessName != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            party.businessName!,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        balance > 0 ? 'You Owe' : 'They Owe',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: color,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${balance.abs().toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (party.phone != null)
                    _buildQuickActionButton(
                      Icons.call,
                      'Call',
                      () => _launchPhone(party.phone!),
                    ),
                  _buildQuickActionButton(
                    Icons.add,
                    'Add Credit',
                    () => _navigateToAddTransaction('credit'),
                  ),
                  _buildQuickActionButton(
                    Icons.payment,
                    'Add Payment',
                    () => _navigateToAddTransaction('payment'),
                  ),
                  _buildQuickActionButton(
                    Icons.description,
                    'Statement',
                    () => _generateStatement(),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickActionButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 10),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsTab(BuildContext context) {
    return Consumer<TransactionViewModel>(
      builder: (context, txnVM, _) {
        if (txnVM.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (txnVM.partyTransactions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No transactions yet',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: txnVM.partyTransactions.length,
          itemBuilder: (context, index) {
            final txn = txnVM.partyTransactions[index];
            final isCredit = txn.type == 'credit';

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
                title: Text(isCredit ? 'Credit' : 'Payment'),
                subtitle: Text(txn.date.toString().split(' ')[0]),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${txn.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isCredit
                            ? AppTheme.debtColor
                            : AppTheme.creditColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSummaryTab(BuildContext context, Party party) {
    return Consumer<TransactionViewModel>(
      builder: (context, txnVM, _) {
        double totalCredit = 0;
        double totalPayment = 0;

        for (var txn in txnVM.partyTransactions) {
          if (txn.type == 'credit') {
            totalCredit += txn.amount;
          } else {
            totalPayment += txn.amount;
          }
        }

        final balance = totalCredit - totalPayment;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildSummaryCard('Total Credit', '₹${totalCredit.toStringAsFixed(2)}', AppTheme.debtColor),
              const SizedBox(height: 12),
              _buildSummaryCard('Total Payment', '₹${totalPayment.toStringAsFixed(2)}', AppTheme.creditColor),
              const SizedBox(height: 12),
              _buildSummaryCard('Current Balance', '₹${balance.abs().toStringAsFixed(2)}', balance > 0 ? AppTheme.debtColor : balance < 0 ? AppTheme.creditColor : Colors.grey),
              const SizedBox(height: 12),
              _buildInfoCard('Party Details', [
                ['Name', party.name],
                if (party.phone != null) ['Phone', party.phone!],
                if (party.businessName != null) ['Business', party.businessName!],
                ['Category', party.category],
                if (party.address != null) ['Address', party.address!],
              ]),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(String title, String amount, Color color) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.1),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              amount,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, List<List<String>> items) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            ...items.map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item[0],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                    Text(
                      item[1],
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  void _navigateToAddTransaction(String type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(
          partyId: widget.partyId,
          transactionType: type,
        ),
      ),
    );
  }

  void _showAddTransactionDialog() {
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

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Party'),
        content: const Text('Delete this party? All transactions will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final partyVM = context.read<PartyViewModel>();
              partyVM.deleteParty(widget.partyId);
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _launchPhone(String phoneNumber) async {
    final uri = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _generateStatement() async {
    final partyVM = context.read<PartyViewModel>();
    final txnVM = context.read<TransactionViewModel>();
    final party = partyVM.selectedParty;

    if (party == null) return;

    try {
      final pdfService = PDFService();
      final filePath = await pdfService.generatePartyStatement(
        party: party,
        transactions: txnVM.partyTransactions,
        businessName: party.businessName ?? 'Business',
      );

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Statement saved to: $filePath'),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () {
              // TODO: Open file
            },
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating statement: $e')),
      );
    }
  }
}
