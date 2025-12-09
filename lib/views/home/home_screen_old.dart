import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hisaab_kitaab/viewmodels/party_viewmodel.dart';
import 'package:hisaab_kitaab/viewmodels/transaction_viewmodel.dart';
import 'package:hisaab_kitaab/viewmodels/sync_viewmodel.dart';
import 'package:hisaab_kitaab/config/theme.dart';
import 'package:hisaab_kitaab/models/party.dart';
import 'package:hisaab_kitaab/views/parties/party_list_screen.dart';
import 'package:hisaab_kitaab/views/parties/add_party_screen.dart';
import 'package:hisaab_kitaab/views/parties/party_detail_screen.dart';
import 'package:hisaab_kitaab/views/settings/settings_screen.dart';
import 'package:hisaab_kitaab/views/transactions/add_transaction_screen.dart';
import 'package:hisaab_kitaab/views/widgets/floating_calculator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PartyViewModel>().loadParties();
      context.read<TransactionViewModel>().loadAllTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hisaab-Kitaab',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          Consumer<SyncViewModel>(
            builder: (context, syncViewModel, _) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: syncViewModel.isSyncing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Icon(
                          syncViewModel.isOnline ? Icons.cloud_done : Icons.cloud_off,
                          color: syncViewModel.isOnline ? Colors.green : Colors.orange,
                        ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<PartyViewModel>().loadParties();
          await context.read<TransactionViewModel>().loadAllTransactions();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Cards
                Consumer2<PartyViewModel, TransactionViewModel>(
                  builder: (context, partyVM, txnVM, _) {
                    double totalOwed = 0;
                    double totalCredit = 0;

                    for (var party in partyVM.parties) {
                      double balance = 0;
                      for (var txn in txnVM.transactions.where((t) => t.partyId == party.id!)) {
                        if (txn.type == 'credit') {
                          balance += txn.amount;
                        } else {
                          balance -= txn.amount;
                        }
                      }
                      if (balance > 0) {
                        totalOwed += balance;
                      } else if (balance < 0) {
                        totalCredit += -balance;
                      }
                    }

                    return Column(
                      children: [
                        _buildSummaryCard(
                          'Net Balance',
                          '₹${(totalCredit - totalOwed).abs()}',
                          totalCredit >= totalOwed ? AppTheme.creditColor : AppTheme.debtColor,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildMiniCard(
                                'You Owe',
                                '₹$totalOwed',
                                AppTheme.debtColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildMiniCard(
                                'They Owe',
                                '₹$totalCredit',
                                AppTheme.creditColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Quick Actions
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildQuickActionButton(
                        context,
                        Icons.person_add,
                        'Add Party',
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddPartyScreen(),
                            ),
                          );
                        },
                      ),
                      _buildQuickActionButton(
                        context,
                        Icons.add_circle,
                        'Add Credit',
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PartyListScreen(),
                            ),
                          );
                        },
                      ),
                      _buildQuickActionButton(
                        context,
                        Icons.payment,
                        'Add Payment',
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PartyListScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Parties Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Parties',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PartyListScreen(),
                          ),
                        );
                      },
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Consumer<PartyViewModel>(
                  builder: (context, partyVM, _) {
                    if (partyVM.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (partyVM.parties.isEmpty) {
                      return Center(
                        child: Text(
                          'No parties yet. Add one to get started!',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      );
                    }

                    final partiesWithBalance = partyVM.parties.take(5).toList();

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: partiesWithBalance.length,
                      itemBuilder: (context, index) {
                        final party = partiesWithBalance[index];
                        return _buildPartyCard(context, party);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingCalculator(),
    );
  }

  Widget _buildSummaryCard(String title, String amount, Color color) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.8), color.withOpacity(0.6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              amount,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniCard(String title, String amount, Color color) {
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
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onPressed,
  ) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(16),
            shape: const CircleBorder(),
          ),
          child: Icon(icon, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildPartyCard(BuildContext context, Party party) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(party.name),
        subtitle: Text(party.businessName ?? 'No business name'),
        trailing: Consumer<TransactionViewModel>(
          builder: (context, txnVM, _) {
            double balance = 0;
            for (var txn in txnVM.transactions.where((t) => t.partyId == party.id!)) {
              if (txn.type == 'credit') {
                balance += txn.amount;
              } else {
                balance -= txn.amount;
              }
            }
            return Text(
              '₹${balance.abs()}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: balance > 0 ? AppTheme.debtColor : AppTheme.creditColor,
              ),
            );
          },
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PartyDetailScreen(
                partyId: party.id!,
              ),
            ),
          );
        },
      ),
    );
  }
}
