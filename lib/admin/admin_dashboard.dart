import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../widgets/glass_card.dart';
import '../database_helper.dart';
import '../models/account.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  final String _apiUrl = 'https://spring4-0-0-1.onrender.com/api/v1/accounts/123452';

  late Future<List<Account>> _accountsFuture;
  late Future<List<Map<String, dynamic>>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _accountsFuture = _fetchAllAccounts();
    _usersFuture = DatabaseHelper.instance.getRegisteredUsers();
  }

  Future<List<Account>> _fetchAllAccounts() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        List<Account> accounts = data.map((e) => Account.fromJson(e)).toList();

        for (var acc in accounts) {
          await DatabaseHelper.instance.insertData('accounts', {
            'accId': acc.accId,
            'accountType': acc.accountType,
            'accountNickname': acc.accountNickname,
            'bankName': acc.bankName,
            'balance': acc.balance,
          });
        }
        return accounts;
      }
      throw Exception('Server Error: ${response.statusCode}');
    } catch (e) {
      debugPrint("Admin API Failed. Loading from SQLite...");
      return await DatabaseHelper.instance.getLocalAccounts();
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _accountsFuture = _fetchAllAccounts();
      _usersFuture = DatabaseHelper.instance.getRegisteredUsers();
    });

    // This 'await' is what tells the RefreshIndicator to keep spinning
    // until the data is actually ready.
    try {
      await Future.wait([_accountsFuture, _usersFuture]);
    } catch (e) {
      debugPrint("Refresh failed: $e");
    }
  }
  void _handleLogout() {
    // Clear navigation stack and go back to Login
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //App Bar with Logout Button
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Admin Portal", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF5EEAD4)),
            onPressed: _handleLogout, // Calls the function above
            tooltip: "Logout",
          ),
          const SizedBox(width: 16),
        ],
      ),
      // The rest of your layout logic stays the same:
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isMobile = constraints.maxWidth < 600;

          if (isMobile) {
            return _buildMobileLayout();
          } else {
            return _buildDesktopLayout();
          }
        },
      ),

    );
  }

  // --- DESKTOP LAYOUT (Your Original Side Bar) ---
  Widget _buildDesktopLayout() {
    return Row(
      children: [
        NavigationRail(
          backgroundColor: const Color(0xFF1E293B),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (int index) => setState(() => _selectedIndex = index),
          labelType: NavigationRailLabelType.all,
          selectedIconTheme: const IconThemeData(color: Color(0xFF5EEAD4)),
          unselectedLabelTextStyle: const TextStyle(color: Colors.white38),
          selectedLabelTextStyle: const TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.bold),
          destinations: const [
            NavigationRailDestination(icon: Icon(Icons.dashboard), label: Text('Stats')),
            NavigationRailDestination(icon: Icon(Icons.account_balance), label: Text('Accounts')),
            NavigationRailDestination(icon: Icon(Icons.people), label: Text('App Users')),
          ],
        ),
        const VerticalDivider(thickness: 1, width: 1, color: Colors.white10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(32),
            child: _buildSelectedContent(),
          ),
        ),
      ],
    );
  }

  // --- MOBILE LAYOUT (New Bottom Bar) ---
  // --- MOBILE LAYOUT ---
  Widget _buildMobileLayout() {
    // We removed the 'Scaffold' here because the parent already has one!
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildSelectedContent(),
          ),
        ),
        // We manually add the bottom bar here
        BottomNavigationBar(
          backgroundColor: const Color(0xFF1E293B),
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          selectedItemColor: const Color(0xFF5EEAD4),
          unselectedItemColor: Colors.white38,
          type: BottomNavigationBarType.fixed, // Fixes shifting icons
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Stats'),
            BottomNavigationBarItem(icon: Icon(Icons.account_balance), label: 'Accounts'),
            BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
          ],
        ),
      ],
    );
  }

  Widget _buildSelectedContent() {
    switch (_selectedIndex) {
      case 0: return _buildStatsView();
      case 1: return _buildUserManagementView();
      case 2: return _buildRegisteredUsersView();
      default: return const Center(child: Text("Feature Coming Soon"));
    }
  }

  // --- 1. STATS VIEW (RESPONSIVE FIX) ---
  Widget _buildStatsView() {
    return FutureBuilder<List<Account>>(
      future: _accountsFuture,
      builder: (context, snapshot) {
        // ... (Keep your existing variable calculation code) ...
        double totalBalance = 0;
        int accountCount = 0;
        if (snapshot.hasData) {
          accountCount = snapshot.data!.length;
          for (var acc in snapshot.data!) {
            totalBalance += acc.balance;
          }
        }

        double screenWidth = MediaQuery.of(context).size.width;
        bool isMobile = screenWidth < 800;

        // NEW: Wrap with RefreshIndicator
        return RefreshIndicator(
          onRefresh: _refreshData, // Call the refresh function
          color: const Color(0xFF5EEAD4), // Cyan spinner
          backgroundColor: const Color(0xFF1E293B),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(), // REQUIRED for pull-to-refresh
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("System Overview", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 30),

                if (isMobile)
                  Column(
                    children: [
                      _buildStatCard("Total Liquidity", "JOD ${totalBalance.toStringAsFixed(2)}", Icons.account_balance_wallet, isVertical: true),
                      const SizedBox(height: 16),
                      _buildStatCard("Active Accounts", "$accountCount", Icons.account_tree, isVertical: true),
                      const SizedBox(height: 16),
                      _buildStatCard("System Health", "Online", Icons.check_circle_outline, isVertical: true),
                    ],
                  )
                else
                  Row(
                    children: [
                      _buildStatCard("Total Liquidity", "JOD ${totalBalance.toStringAsFixed(2)}", Icons.account_balance_wallet),
                      _buildStatCard("Active Accounts", "$accountCount", Icons.account_tree),
                      _buildStatCard("System Health", "Online", Icons.check_circle_outline),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- 2. ACCOUNTS VIEW ---
  Widget _buildUserManagementView() {
    return RefreshIndicator( // Wrap the whole view
      onRefresh: _refreshData,
      color: const Color(0xFF5EEAD4),
      backgroundColor: const Color(0xFF1E293B),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(), // REQUIRED
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Bank Accounts", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 20),
            // We use a Container with height to ensure the GlassCard takes up space but allows scrolling
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.7, // Give it constraints
              child: GlassCard(
                child: FutureBuilder<List<Account>>(
                  future: _accountsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xFF5EEAD4)));
                    }
                    final accounts = snapshot.data ?? [];
                    if (accounts.isEmpty) return const Center(child: Text("No accounts found", style: TextStyle(color: Colors.white)));

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 64),
                        child: DataTable(
                          headingTextStyle: const TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.bold),
                          dataTextStyle: const TextStyle(color: Colors.white),
                          columns: const [
                            DataColumn(label: Text('Bank')),
                            DataColumn(label: Text('Type')),
                            DataColumn(label: Text('Balance')),
                          ],
                          rows: accounts.map((acc) => DataRow(cells: [
                            DataCell(Text(acc.bankName)),
                            DataCell(Text(acc.accountType)),
                            DataCell(Text("JOD ${acc.balance.toStringAsFixed(2)}")),
                          ])).toList(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 3. REGISTERED USERS VIEW ---
  // --- 3. REGISTERED USERS VIEW (With Delete Button) ---
  Widget _buildRegisteredUsersView() {
    return RefreshIndicator( // Wrap the whole view
      onRefresh: _refreshData,
      color: const Color(0xFF5EEAD4),
      backgroundColor: const Color(0xFF1E293B),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(), // REQUIRED
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row with Delete Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Registered Users", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.redAccent, size: 30),
                  tooltip: "Clear All Users",
                  onPressed: () { _showDeleteConfirmation(); },
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(top: 8.0, bottom: 20),
              child: Text("Users who have signed up locally on this device.", style: TextStyle(color: Colors.white54)),
            ),

            SizedBox(
              height: MediaQuery.of(context).size.height * 0.7,
              child: GlassCard(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _usersFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xFF5EEAD4)));
                    }
                    final users = snapshot.data ?? [];
                    if (users.isEmpty) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_off, size: 40, color: Colors.white24),
                            SizedBox(height: 10),
                            Text("No users registered yet.", style: TextStyle(color: Colors.white38)),
                          ],
                        ),
                      );
                    }
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 64),
                        child: DataTable(
                          headingTextStyle: const TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.bold),
                          dataTextStyle: const TextStyle(color: Colors.white),
                          columns: const [
                            DataColumn(label: Text('ID')),
                            DataColumn(label: Text('Name')),
                            DataColumn(label: Text('Email')),
                          ],
                          rows: users.map((user) => DataRow(cells: [
                            DataCell(Text("#${user['id']}")),
                            DataCell(Text(user['fullName'] ?? 'Unknown')),
                            DataCell(Text(user['email'] ?? '')),
                          ])).toList(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- CONFIRMATION DIALOG ---
  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Clear Database?", style: TextStyle(color: Colors.white)),
        content: const Text(
          "This will remove ALL registered users from the local database. You cannot undo this.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); // Close dialog

              // 1. Delete Users
              await DatabaseHelper.instance.deleteAllUsers();

              // 2. Refresh the UI
              _refreshData();

              // 3. Show Success Message
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All users deleted successfully'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            child: const Text("Delete All", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // FIX 3: Updated Card Builder to handle Vertical vs Horizontal
  Widget _buildStatCard(String title, String val, IconData icon, {bool isVertical = false}) {
    // If vertical (mobile), don't use Expanded. If horizontal (desktop), use Expanded to share width.
    Widget content = Padding(
      padding: EdgeInsets.only(right: isVertical ? 0 : 16, bottom: isVertical ? 16 : 0),
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row( // Changed Column to Row for better mobile look (Icon Left, Text Right)
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white38)),
                  const SizedBox(height: 8),
                  Text(val, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
              Icon(icon, color: const Color(0xFF5EEAD4), size: 40),
            ],
          ),
        ),
      ),
    );

    if (isVertical) {
      return content;
    } else {
      return Expanded(child: content);
    }
  }
}