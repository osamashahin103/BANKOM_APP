import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../widgets/glass_card.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  // API Endpoint for your accounts
  final String _apiUrl = 'https://spring4-0-0-1.onrender.com/api/v1/accounts/123452';

  // STUDY NOTE: We store the Future in a variable to avoid re-fetching on every rebuild
  late Future<List<dynamic>> _accountsFuture;

  @override
  void initState() {
    super.initState();
    _accountsFuture = _fetchAllAccounts();
  }

  // --- API LOGIC ---
  Future<List<dynamic>> _fetchAllAccounts() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data is List ? data : [data];
      }
      throw Exception('Server Error: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to connect to API');
    }
  }

  void _refreshData() {
    setState(() {
      _accountsFuture = _fetchAllAccounts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // SIDEBAR
          NavigationRail(
            backgroundColor: const Color(0xFF1E293B),
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() => _selectedIndex = index);
            },
            labelType: NavigationRailLabelType.all,
            selectedIconTheme: const IconThemeData(color: Color(0xFF5EEAD4)),
            unselectedLabelTextStyle: const TextStyle(color: Colors.white38),
            selectedLabelTextStyle: const TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.bold),
            destinations: const [
              NavigationRailDestination(icon: Icon(Icons.dashboard), label: Text('Stats')),
              NavigationRailDestination(icon: Icon(Icons.people), label: Text('Users')),
              NavigationRailDestination(icon: Icon(Icons.account_tree), label: Text('Activity')),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1, color: Colors.white10),

          // MAIN CONTENT
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(32),
              child: _buildSelectedContent(),
            ),
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
        backgroundColor: const Color(0xFF5EEAD4),
        onPressed: _refreshData,
        child: const Icon(Icons.refresh, color: Colors.black),
      )
          : null,
    );
  }

  Widget _buildSelectedContent() {
    switch (_selectedIndex) {
      case 0: return _buildStatsView();
      case 1: return _buildUserManagementView();
      default: return const Center(child: Text("Feature Coming Soon", style: TextStyle(color: Colors.white38)));
    }
  }

  // --- STATS VIEW (DYNAMIC) ---
  Widget _buildStatsView() {
    return FutureBuilder<List<dynamic>>(
      future: _accountsFuture,
      builder: (context, snapshot) {
        double totalBalance = 0;
        int userCount = 0;

        if (snapshot.hasData) {
          userCount = snapshot.data!.length;
          for (var acc in snapshot.data!) {
            totalBalance += (acc['balance'] ?? 0).toDouble();
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("System Overview", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            Row(
              children: [
                _buildStatCard("Total Accounts", "$userCount", Icons.people),
                _buildStatCard("Total Liquidity", "JOD ${totalBalance.toStringAsFixed(2)}", Icons.account_balance_wallet),
                _buildStatCard("System Health", "Active", Icons.check_circle_outline),
              ],
            ),
          ],
        );
      },
    );
  }

  // --- USER MANAGEMENT VIEW (DYNAMIC TABLE) ---
  Widget _buildUserManagementView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Manage Bank Users", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        Expanded(
          child: GlassCard(
            child: FutureBuilder<List<dynamic>>(
              future: _accountsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF5EEAD4)));
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error fetching data", style: TextStyle(color: Colors.red)));
                }

                final accounts = snapshot.data ?? [];

                return SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: DataTable(
                    headingTextStyle: const TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.bold),
                    columns: const [
                      DataColumn(label: Text('Bank')),
                      DataColumn(label: Text('Account Type')),
                      DataColumn(label: Text('Balance')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: accounts.map((acc) => DataRow(cells: [
                      DataCell(Text(acc['bankName'] ?? 'Unknown')),
                      DataCell(Text(acc['accountType'] ?? 'N/A')),
                      DataCell(Text("JOD ${acc['balance']}")),
                      DataCell(Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: const Text("ACTIVE", style: TextStyle(color: Colors.green, fontSize: 10)),
                      )),
                      DataCell(Row(
                        children: [
                          IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 20), onPressed: () {}),
                          IconButton(icon: const Icon(Icons.block, color: Colors.red, size: 20), onPressed: () {}),
                        ],
                      )),
                    ])).toList(),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String val, IconData icon) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(icon, color: const Color(0xFF5EEAD4), size: 40),
                const SizedBox(height: 12),
                Text(title, style: const TextStyle(color: Colors.white38)),
                Text(val, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}