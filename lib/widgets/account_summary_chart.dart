import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/account.dart';
import 'glass_card.dart';

class AccountSummaryChart extends StatelessWidget {
  final List<Account> accounts;

  const AccountSummaryChart({Key? key, required this.accounts}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) return const SizedBox.shrink();

    final double totalBalance =
        accounts.fold(0, (sum, item) => sum + item.balance);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            children: [
              SizedBox(
                height: 200, // Decreased from 220
                child: Stack(
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 4,
                        centerSpaceRadius: 55, // Decreased from 65
                        borderData: FlBorderData(show: false),
                        sections: _showingSections(),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "TOTAL",
                            style: TextStyle(
                              color: Colors.white60,
                              letterSpacing: 1.5,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "JOD ${totalBalance.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontSize: 20, // Adjusted for smaller size
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF5EEAD4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: accounts.asMap().entries.map((entry) {
                  return _buildLegendItem(
                    entry.value.accountNickname,
                    _getColor(entry.key),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<PieChartSectionData> _showingSections() {
    return accounts.asMap().entries.map((entry) {
      return PieChartSectionData(
        color: _getColor(entry.key),
        value: entry.value.balance,
        title: '',
        radius: 16, // Decreased from 18
      );
    }).toList();
  }

  Color _getColor(int index) {
    const colors = [
      Color(0xFF5EEAD4), // cyan
      Color(0xFF818CF8), // indigo
      Color(0xFF22D3EE), // sky
      Color(0xFFA78BFA), // violet
    ];
    return colors[index % colors.length];
  }

  Widget _buildLegendItem(String name, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
