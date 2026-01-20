import 'package:flutter/material.dart';
import 'glass_card.dart';

class DailyAllowanceWidget extends StatelessWidget {
  final double monthlyBudget;
  final double currentSpending;

  const DailyAllowanceWidget({
    Key? key,
    required this.monthlyBudget,
    required this.currentSpending,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Logic to calculate remaining days in the month
    DateTime now = DateTime.now();
    int lastDayOfMonth = DateTime(now.year, now.month + 1, 0).day;
    int remainingDays = (lastDayOfMonth - now.day) + 1;

    double remainingBudget = monthlyBudget - currentSpending;
    if (remainingBudget < 0) remainingBudget = 0;

    double dailyAllowance = remainingBudget / remainingDays;

    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.tips_and_updates_rounded, color: Color(0xFF5EEAD4), size: 20),
                SizedBox(width: 8),
                Text(
                  'SMART ADVISOR',
                  style: TextStyle(
                    color: Color(0xFF5EEAD4),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'JOD ${dailyAllowance.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Your recommended daily spend',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const Divider(color: Colors.white10, height: 24),
            Text(
              'You have JOD ${remainingBudget.toStringAsFixed(2)} left for the next $remainingDays days.',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}