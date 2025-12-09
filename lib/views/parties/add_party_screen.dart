import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hisaab_kitaab/viewmodels/party_viewmodel.dart';
import 'package:hisaab_kitaab/models/party.dart';

class AddPartyScreen extends StatefulWidget {
  final Party? party;

  const AddPartyScreen({Key? key, this.party}) : super(key: key);

  @override
  State<AddPartyScreen> createState() => _AddPartyScreenState();
}

class _AddPartyScreenState extends State<AddPartyScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _businessNameController;
  late TextEditingController _addressController;
  String _selectedCategory = 'Other';

  final List<String> _categories = ['Supplier', 'Vendor', 'Customer', 'Other'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.party?.name ?? '');
    _phoneController = TextEditingController(text: widget.party?.phone ?? '');
    _businessNameController = TextEditingController(text: widget.party?.businessName ?? '');
    _addressController = TextEditingController(text: widget.party?.address ?? '');
    _selectedCategory = widget.party?.category ?? 'Other';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _businessNameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _saveParty() {
    // Validation
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 12),
              Text('Please enter party name'),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    final party = Party(
      id: widget.party?.id,
      name: _nameController.text,
      phone: _phoneController.text.isNotEmpty ? _phoneController.text : null,
      businessName: _businessNameController.text.isNotEmpty ? _businessNameController.text : null,
      address: _addressController.text.isNotEmpty ? _addressController.text : null,
      category: _selectedCategory,
    );

    final viewModel = context.read<PartyViewModel>();
    if (widget.party == null) {
      viewModel.addParty(party);
      
      // Show success feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Text('${_nameController.text} added successfully'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else {
      viewModel.updateParty(party);
      
      // Show success feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                const Text('Party updated successfully'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.party == null ? 'Add Party' : 'Edit Party'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Party Name (Required)
            Text(
              'Party Name *',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'Enter party name',
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 20),

            // Phone Number
            Text(
              'Phone Number',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: 'Enter phone number',
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 20),

            // Business Name
            Text(
              'Business Name',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _businessNameController,
              decoration: const InputDecoration(
                hintText: 'Enter business name',
                prefixIcon: Icon(Icons.business),
              ),
            ),
            const SizedBox(height: 20),

            // Address
            Text(
              'Address',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _addressController,
              minLines: 3,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Enter address',
                prefixIcon: Icon(Icons.location_on),
              ),
            ),
            const SizedBox(height: 20),

            // Category
            Text(
              'Category',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: _selectedCategory,
              isExpanded: true,
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
            ),
            const SizedBox(height: 30),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveParty,
                child: Text(widget.party == null ? 'Add Party' : 'Update Party'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
