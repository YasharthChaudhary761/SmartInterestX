import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../providers/contact_provider.dart';
import '../models/contact_model.dart';
import 'contacts_screen.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form field controllers
  final _amountController = TextEditingController();
  final _rateController = TextEditingController();

  // Form state
  TransactionType _selectedType = TransactionType.given;
  DateTime _selectedDate = DateTime.now();
  ContactModel? _selectedContact;
  bool _isSubmitting = false;

  @override
  void dispose() {
    // Always dispose controllers to avoid memory leaks
    _amountController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contactProvider = context.watch<ContactProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Loan'),
        backgroundColor: const Color(0xFF93C572),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Section: Contact ──
              _SectionLabel('Select Contact'),
              const SizedBox(height: 8),
              _buildContactDropdown(contactProvider),

              const SizedBox(height: 20),

              // ── Section: Loan Type ──
              _SectionLabel('Loan Type'),
              const SizedBox(height: 8),
              _buildTypeSelector(),

              const SizedBox(height: 20),

              // ── Section: Amount ──
              _SectionLabel('Principal Amount (₹)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'e.g. 50000',
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Enter a valid amount greater than 0';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // ── Section: Interest Rate ──
              _SectionLabel('Interest Rate (% per year)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _rateController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'e.g. 12',
                  prefixIcon: Icon(Icons.percent),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an interest rate';
                  }
                  final rate = double.tryParse(value);
                  if (rate == null || rate < 0 || rate > 100) {
                    return 'Enter a valid rate between 0 and 100';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // ── Section: Start Date ──
              _SectionLabel('Start Date'),
              const SizedBox(height: 8),
              _buildDatePicker(),

              const SizedBox(height: 32),

              // ── Submit Button ──
              _isSubmitting
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF93C572),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text(
                        'Save Loan',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Contact Dropdown ──
  Widget _buildContactDropdown(ContactProvider contactProvider) {
    if (contactProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (contactProvider.contacts.isEmpty) {
      // Prompt user to add a contact first
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.orange),
          borderRadius: BorderRadius.circular(10),
          color: Colors.orange[50],
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.orange),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('No contacts found'),
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ContactsScreen()),
                    ),
                    child: const Text('Add a contact first →'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return DropdownButtonFormField<ContactModel>(
      value: _selectedContact,
      hint: const Text('Choose borrower / lender'),
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        prefixIcon: const Icon(Icons.person),
      ),
      items: contactProvider.contacts.map((contact) {
        return DropdownMenuItem<ContactModel>(
          value: contact,
          child: Text('${contact.name}  •  ${contact.mobile}'),
        );
      }).toList(),
      onChanged: (contact) => setState(() => _selectedContact = contact),
      validator: (_) =>
          _selectedContact == null ? 'Please select a contact' : null,
    );
  }

  // ── Given / Taken Toggle ──
  Widget _buildTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _TypeButton(
            label: 'Given (I Lent)',
            icon: Icons.arrow_upward,
            isSelected: _selectedType == TransactionType.given,
            selectedColor: Colors.green[700]!,
            onTap: () => setState(() => _selectedType = TransactionType.given),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _TypeButton(
            label: 'Taken (I Borrowed)',
            icon: Icons.arrow_downward,
            isSelected: _selectedType == TransactionType.taken,
            selectedColor: Colors.red[700]!,
            onTap: () => setState(() => _selectedType = TransactionType.taken),
          ),
        ),
      ],
    );
  }

  // ── Date Picker Row ──
  Widget _buildDatePicker() {
    return InkWell(
      onTap: _pickDate,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[400]!),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: Colors.grey),
            const SizedBox(width: 12),
            Text(
              DateFormat('dd MMMM yyyy').format(_selectedDate),
              style: const TextStyle(fontSize: 15),
            ),
            const Spacer(),
            const Icon(Icons.arrow_drop_down, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submitForm() async {
    // Run all validators
    if (!_formKey.currentState!.validate()) return;
    if (_selectedContact == null) return;

    setState(() => _isSubmitting = true);

    final txProvider = context.read<TransactionProvider>();

    final success = await txProvider.addTransaction(
      contactId: _selectedContact!.id,
      contactName: _selectedContact!.name,
      amount: double.parse(_amountController.text),
      type: _selectedType,
      interestRate: double.parse(_rateController.text),
      startDate: _selectedDate,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Loan added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(txProvider.errorMessage ?? 'Something went wrong'),
          backgroundColor: Colors.red,
        ),
      );
      txProvider.clearError();
    }
  }
}

// Small label widget used above each form field
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
    );
  }
}

// Given / Taken toggle button
class _TypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color selectedColor;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor.withOpacity(0.12) : Colors.white,
          border: Border.all(
            color: isSelected ? selectedColor : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? selectedColor : Colors.grey,
              size: 22,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? selectedColor : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
