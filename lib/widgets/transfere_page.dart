import 'package:flutter/material.dart';
import '../models/account.dart';
import '../widgets/glass_card.dart';

class TransferPage extends StatefulWidget {
  final List<Account> availableAccounts;

  const TransferPage({Key? key, required this.availableAccounts}) : super(key: key);

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  int _selectedMethod = 0; // 0: IBAN, 1: Phone, 2: Alias
  Account? _selectedSourceAccount;

  final _amountController = TextEditingController();
  final _recipientController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.availableAccounts.isNotEmpty) {
      _selectedSourceAccount = widget.availableAccounts.first;
    }
  }

  void _showVerificationDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_user_rounded, color: Color(0xFF5EEAD4), size: 50),
                const SizedBox(height: 16),
                const Text(
                  'Verify Transfer',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                _buildInfoRow('Amount', 'JOD ${_amountController.text}'),
                _buildInfoRow('From', _selectedSourceAccount?.accountNickname ?? ''),
                _buildInfoRow('To', _recipientController.text),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5EEAD4),
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      Navigator.pop(context); // Close dialog
                      _showSuccessScreen();
                    },
                    child: const Text('CONFIRM & SEND', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('CANCEL', style: TextStyle(color: Colors.white38)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSuccessScreen() {
    showGeneralDialog(
      context: context,
      pageBuilder: (context, anim1, anim2) => Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded, color: Color(0xFF5EEAD4), size: 100),
              const SizedBox(height: 24),
              const Text(
                'Transfer Successful!',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                'JOD ${_amountController.text} has been sent.',
                style: const TextStyle(color: Colors.white60, fontSize: 16),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white10,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                onPressed: () {
                  Navigator.pop(context); // Exit success screen
                  Navigator.pop(context); // Exit transfer page
                },
                child: const Text('BACK TO HOME'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white38)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text('Transfer Money'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("From Account",
                style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Account>(
                    value: _selectedSourceAccount,
                    dropdownColor: const Color(0xFF1E293B),
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF5EEAD4)),
                    items: widget.availableAccounts.map((Account acc) {
                      return DropdownMenuItem<Account>(
                        value: acc,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(acc.bankName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                Text(acc.accountNickname, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                              ],
                            ),
                            Text("JD ${acc.balance.toStringAsFixed(2)}",
                                style: const TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.bold)),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (Account? newValue) {
                      setState(() {
                        _selectedSourceAccount = newValue;
                      });
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _buildMethodBtn('IBAN', 0),
                  _buildMethodBtn('Phone', 1),
                  _buildMethodBtn('Alias', 2),
                ],
              ),
            ),

            const SizedBox(height: 30),

            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedMethod == 0 ? 'Recipient IBAN' : _selectedMethod == 1 ? 'Phone Number' : 'Recipient Alias',
                      style: const TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.bold),
                    ),
                    TextField(
                      controller: _recipientController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: _selectedMethod == 0 ? 'JO00 0000...' : _selectedMethod == 1 ? '079...' : 'Username',
                        hintStyle: const TextStyle(color: Colors.white24),
                        enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Text('Amount (JOD)', style: TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.bold)),
                    TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 24, color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: '0.00',
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5EEAD4),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  if (_amountController.text.isEmpty || _recipientController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please fill in all fields'))
                    );
                    return;
                  }

                  double? amount = double.tryParse(_amountController.text);
                  if (amount == null || amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter a valid amount'))
                    );
                    return;
                  }

                  if (_selectedSourceAccount != null && amount > _selectedSourceAccount!.balance) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Insufficient balance in selected account!'))
                    );
                    return;
                  }
                  _showVerificationDialog();
                },
                child: const Text('CONFIRM TRANSFER', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodBtn(String label, int index) {
    bool isSelected = _selectedMethod == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedMethod = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF5EEAD4) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(label, style: TextStyle(color: isSelected ? Colors.black : Colors.white60, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}
