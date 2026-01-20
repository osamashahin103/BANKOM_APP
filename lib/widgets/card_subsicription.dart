import 'package:flutter/material.dart';
import '../models/card.dart' as model_card;
import '../widgets/glass_card.dart';

class CardSubscriptionsPage extends StatefulWidget {
  final model_card.Card card;

  const CardSubscriptionsPage({Key? key, required this.card}) : super(key: key);

  @override
  State<CardSubscriptionsPage> createState() => _CardSubscriptionsPageState();
}

class _CardSubscriptionsPageState extends State<CardSubscriptionsPage> {
  // Mock list of subscriptions to allow local removal/cancellation
  final List<Map<String, dynamic>> _subscriptions = [
    {"name": "Netflix", "plan": "Monthly", "price": "9.99", "icon": Icons.movie_filter},
    {"name": "Spotify", "plan": "Premium", "price": "4.99", "icon": Icons.music_note},
    {"name": "iCloud", "plan": "50GB Storage", "price": "0.99", "icon": Icons.cloud_queue},
    {"name": "ChatGPT Plus", "plan": "AI Tools", "price": "20.00", "icon": Icons.auto_awesome},
  ];

  void _cancelSubscription(int index) {
    String subName = _subscriptions[index]['name'];
    setState(() {
      _subscriptions.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$subName subscription cancelled successfully.'),
        backgroundColor: Colors.redAccent.withOpacity(0.8),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.card.cardHolderName} Subs'),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // Visual card preview
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GlassCard(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.card.cardType.toUpperCase(),
                        style: const TextStyle(color: Color(0xFF5EEAD4), letterSpacing: 2, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Text(widget.card.cardNumber.replaceRange(0, 12, '**** **** **** '),
                        style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(24),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("Active Recurring Payments",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
          Expanded(
            child: _subscriptions.isEmpty
                ? const Center(child: Text("No active subscriptions found", style: TextStyle(color: Colors.white38)))
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _subscriptions.length,
              itemBuilder: (context, index) {
                final sub = _subscriptions[index];
                return _buildSubscriptionItem(
                    index,
                    sub['name'],
                    sub['plan'],
                    sub['price'],
                    sub['icon']
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionItem(int index, String title, String type, String price, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF5EEAD4).withOpacity(0.1),
            child: Icon(icon, color: const Color(0xFF5EEAD4)),
          ),
          title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          subtitle: Text("JOD $price / $type", style: const TextStyle(color: Colors.white38)),
          trailing: IconButton(
            icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent),
            onPressed: () => _showCancelConfirmation(index),
            tooltip: 'Cancel Subscription',
          ),
        ),
      ),
    );
  }

  void _showCancelConfirmation(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Cancel Subscription?"),
        content: Text("Are you sure you want to cancel your ${_subscriptions[index]['name']} payment?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CLOSE", style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(context);
              _cancelSubscription(index);
            },
            child: const Text("CANCEL SUBSCRIPTION", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}