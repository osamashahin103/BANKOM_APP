import 'package:flutter/material.dart';
import '../models/account.dart';
import '../widgets/glass_card.dart';

class AccountDetailsPage extends StatelessWidget {
  final Account account;
  const AccountDetailsPage({Key? key, required this.account}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(account.accountNickname)),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Text('Available Balance', style: TextStyle(color: Colors.white60)),
          Text('JOD ${account.balance.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF5EEAD4))),
          const SizedBox(height: 30),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text('Recent Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: 5, // Placeholder count
                      itemBuilder: (context, index) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Colors.white10,
                            child: Icon(index % 2 == 0 ? Icons.arrow_downward : Icons.arrow_upward,
                                color: index % 2 == 0 ? Colors.redAccent : Colors.greenAccent),
                          ),
                          title: Text(index % 2 == 0 ? 'Netflix Subscription' : 'Salary Deposit'),
                          subtitle: const Text('Jan 12, 2026'),
                          trailing: Text(
                            index % 2 == 0 ? '- JD 9.99' : '+ JD 1200.00',
                            style: TextStyle(fontWeight: FontWeight.bold,
                                color: index % 2 == 0 ? Colors.white : const Color(0xFF5EEAD4)),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}