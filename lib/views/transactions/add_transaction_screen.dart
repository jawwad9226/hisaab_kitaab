import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:hisaab_kitaab/models/party.dart';
import 'package:hisaab_kitaab/models/transaction.dart';
import 'package:hisaab_kitaab/viewmodels/party_viewmodel.dart';
import 'package:hisaab_kitaab/viewmodels/transaction_viewmodel.dart';
import 'package:hisaab_kitaab/config/theme.dart';
import 'package:hisaab_kitaab/services/notification_service.dart';
import 'package:hisaab_kitaab/services/firebase_config.dart';

class AddTransactionScreen extends StatefulWidget {
  final int partyId;
  final Transaction? transaction;
  final String transactionType; // 'credit' or 'payment'

  const AddTransactionScreen({
    Key? key,
    required this.partyId,
    this.transaction,
    this.transactionType = 'credit',
  }) : super(key: key);

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late DateTime _selectedDate;
  late String _selectedPaymentMethod;
  late Party _selectedParty;

  final List<String> _paymentMethods = ['Cash', 'UPI', 'Cheque', 'Bank Transfer'];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.transaction?.amount.toString() ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.transaction?.description ?? '',
    );
    _selectedDate = widget.transaction?.date ?? DateTime.now();
    _selectedPaymentMethod = widget.transaction?.paymentMethod ?? 'Cash';
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PartyViewModel>().selectParty(widget.partyId);
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveTransaction() async {
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter amount')),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid amount')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final transaction = Transaction(
        id: widget.transaction?.id,
        partyId: widget.partyId,
        type: widget.transactionType,
        amount: amount,
        date: _selectedDate,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        paymentMethod:
            widget.transactionType == 'payment' ? _selectedPaymentMethod : null,
      );

      final viewModel = context.read<TransactionViewModel>();
      final partyVM = context.read<PartyViewModel>();
      final party = partyVM.selectedParty;

      if (widget.transaction == null) {
        await viewModel.addTransaction(transaction);
        
        // Log analytics event
        await FirebaseConfig.logTransactionCreated(
          type: widget.transactionType,
          amount: amount,
        );

        // Show notification for new transaction
        if (party != null) {
          final message =
              '${widget.transactionType.toUpperCase()}: ₹${amount.toStringAsFixed(0)} - ${party.name}';
          final notificationId = (party.id ?? const Uuid().v1().hashCode).hashCode.abs();
          await NotificationService().showNotification(
            id: notificationId,
            title: 'Transaction Recorded',
            body: message,
          );
        }

        // Show success feedback
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${widget.transactionType.toUpperCase()} recorded successfully',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        await viewModel.updateTransaction(transaction);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Transaction updated successfully'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }

      // Wait a bit for the snackbar to be visible, then navigate back
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (mounted) {
        Navigator.pop(context, true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving transaction: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCredit = widget.transactionType == 'credit';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transaction == null
              ? 'Add ${isCredit ? 'Credit' : 'Payment'}'
              : 'Edit Transaction',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Party Name (Display)
            Text(
              'Party',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Consumer<PartyViewModel>(
              builder: (context, partyVM, _) {
                final party = partyVM.selectedParty;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          party?.name ?? 'Loading...',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (party?.businessName != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            party!.businessName!,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Amount
            Text(
              'Amount *',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter amount',
                prefixIcon: const Icon(Icons.currency_rupee),
                prefixText: '₹ ',
              ),
            ),
            const SizedBox(height: 20),

            // Date
            Text(
              'Date',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (pickedDate != null) {
                  setState(() {
                    _selectedDate = pickedDate;
                  });
                }
              },
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Payment Method (for payments only)
            if (!isCredit) ...[
              Text(
                'Payment Method',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              DropdownButton<String>(
                value: _selectedPaymentMethod,
                isExpanded: true,
                items: _paymentMethods.map((method) {
                  return DropdownMenuItem(
                    value: method,
                    child: Text(method),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPaymentMethod = value!;
                  });
                },
              ),
              const SizedBox(height: 20),
            ],

            // Description
            Text(
              'Description (Optional)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Enter description or notes',
                prefixIcon: Icon(Icons.note),
              ),
            ),
            const SizedBox(height: 30),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveTransaction,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        widget.transaction == null ? 'Save Transaction' : 'Update Transaction',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
