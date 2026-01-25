import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../database_helper.dart';

import '../models/account.dart';
import '../models/loan.dart';
import '../models/card.dart' as model_card;
import '../models/deposits.dart';
import '../widgets/account_summary_chart.dart';
import '../widgets/glass_card.dart';
import '../widgets/daily_allowance_widget.dart';
import '../widgets/transfere_page.dart';
import '../widgets/account_details.dart';
import '../widgets/card_subsicription.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Account>> _accountsFuture;
  late Future<List<Loan>> _loansFuture;
  late Future<List<model_card.Card>> _cardsFuture;
  late Future<List<Deposits>> _depositsFuture;

  // --- LOGOUT LOGIC ---
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconTheme(
                  data: const IconThemeData(
                    color: Color(0xFF5EEAD4),
                    size: 42,
                  ),
                  child: const Icon(Icons.logout_rounded),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Logout',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Are you sure you want to sign out?',
                  style: TextStyle(color: Colors.white60),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'CANCEL',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5EEAD4),
                          foregroundColor: Colors.black,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushReplacementNamed(context, '/');
                        },
                        child: const Text('LOGOUT'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _accountsFuture = fetchAccounts();
    _loansFuture = fetchLoans();
    _cardsFuture = fetchCards();
    _depositsFuture = fetchDeposits();
  }

  // --- UPDATED FETCH ACCOUNTS (WITH OFFLINE SYNC) ---
  Future<List<Account>> fetchAccounts() async {
    try {
      final response = await http.get(
        Uri.parse('https://spring4-0-0-1.onrender.com/api/v1/accounts/123452'),
      );
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        List<Account> accounts = data.map((e) => Account.fromJson(e)).toList();

        // SAVE TO LOCAL DB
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
      throw Exception('Server Error');
    } catch (e) {
      // FALLBACK: LOAD FROM LOCAL DB
      debugPrint("API Error: Fetching local accounts...");
      return await DatabaseHelper.instance.getLocalAccounts();
    }
  }

  // --- UPDATED FETCH LOANS (WITH OFFLINE SYNC) ---
  Future<List<Loan>> fetchLoans() async {
    try {
      final response = await http.get(
        Uri.parse('https://spring4-0-0-1.onrender.com/api/v1/loans/123452'),
      );
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        List<Loan> loans = data.map((e) => Loan.fromJson(e)).toList();

        // SAVE TO LOCAL DB
        for (var loan in loans) {
          await DatabaseHelper.instance.insertData('loans', {
            'loanId': loan.loanId,
            'loanType': loan.loanType,
            'amount': loan.amount,
            'remainingAmount': loan.remainingAmount,
            'bankName': loan.bankname,
          });
        }
        return loans;
      }
      throw Exception('Server Error');
    } catch (e) {
      // FALLBACK: LOAD FROM LOCAL DB
      debugPrint("API Error: Fetching local loans...");
      return await DatabaseHelper.instance.getLocalLoans();
    }
  }

  // --- UPDATED FETCH CARDS (WITH OFFLINE SYNC) ---
  Future<List<model_card.Card>> fetchCards() async {
    try {
      final response = await http.get(
        Uri.parse('https://spring4-0-0-1.onrender.com/api/v1/cards/123452'),
      );
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        List<model_card.Card> cards = data.map((e) => model_card.Card.fromJson(e)).toList();

        // SAVE TO LOCAL DB
        for (var card in cards) {
          await DatabaseHelper.instance.insertData('cards', {
            'cardNumber': card.cardNumber,
            'cardType': card.cardType,
            'cardHolderName': card.cardHolderName,
          });
        }
        return cards;
      }
      throw Exception('Server Error');
    } catch (e) {
      // FALLBACK: LOAD FROM LOCAL DB
      debugPrint("API Error: Fetching local cards...");
      return await DatabaseHelper.instance.getLocalCards();
    }
  }

  // --- UPDATED FETCH DEPOSITS (WITH OFFLINE SYNC) ---
  Future<List<Deposits>> fetchDeposits() async {
    try {
      final response = await http.get(
        Uri.parse('https://spring4-0-0-1.onrender.com/api/v1/deposits/123452'),
      );
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        List<Deposits> deposits = data.map((e) => Deposits.fromJson(e)).toList();

        // SAVE TO LOCAL DB
        for (var deposit in deposits) {
          await DatabaseHelper.instance.insertData('deposits', {
            'depositId': deposit.depositId,
            'depositAmount': deposit.depositAmount,
            'rate': deposit.rate,
            'endDate': deposit.endDate,
            'bankName': deposit.bankName,
            'depositAccountNumber': deposit.depositAccountNumber,
          });
        }
        return deposits;
      }
      throw Exception('Server Error');
    } catch (e) {
      // FALLBACK: LOAD FROM LOCAL DB
      debugPrint("API Error: Fetching local deposits...");
      return await DatabaseHelper.instance.getLocalDeposits();
    }
  }

  // --- UI BUILDER (UNCHANGED) ---
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text('BANKOM', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: Color(0xFF5EEAD4)),
              onPressed: () => _showLogoutDialog(context),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Accounts', icon: Icon(Icons.account_balance)),
              Tab(text: 'Loans', icon: Icon(Icons.monetization_on)),
              Tab(text: 'Cards', icon: Icon(Icons.credit_card)),
              Tab(text: 'Deposits', icon: Icon(Icons.savings)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAccountsTab(),
            _buildLoansTab(),
            _buildCardsTab(),
            _buildDepositsTab(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFF5EEAD4),
          onPressed: () async {
            try {
              List<Account> accounts = await _accountsFuture;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TransferPage(availableAccounts: accounts),
                ),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please wait for accounts to load...')),
              );
            }
          },
          child: const Icon(Icons.send_rounded, color: Colors.black),
        ),
      ),
    );
  }

  Widget _buildAccountsTab() {
    return FutureBuilder<List<Account>>(
      future: _accountsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF5EEAD4)),
          );
        }
        // NOTE: We generally won't hit "hasError" now because we catch errors and load from DB.
        // But if DB is empty AND API fails, we might still have an empty list.

        final accounts = snapshot.data ?? [];

        if (accounts.isEmpty) {
          return const Center(child: Text('No accounts found (Offline & No Cache)'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Your Accounts',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 12),
            ...accounts.map((acc) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildProfessionalAccountCard(acc),
            )).toList(),
            const SizedBox(height: 20),
            const DailyAllowanceWidget(
              monthlyBudget: 750.0,
              currentSpending: 210.0,
            ),
            const SizedBox(height: 24),
            const Center(
              child: Text(
                'Wealth Distribution',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            AccountSummaryChart(accounts: accounts),
            const Divider(color: Colors.white10, height: 40),
          ],
        );
      },
    );
  }

  Widget _buildProfessionalAccountCard(Account acc) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AccountDetailsPage(account: acc),
          ),
        );
      },
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF5EEAD4).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.account_balance_wallet, color: Color(0xFF5EEAD4)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      acc.bankName.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF5EEAD4),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      acc.accountType,
                      style: const TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text(
                'JOD ${acc.balance.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Color(0xFFFBFBFB),
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoansTab() {
    return FutureBuilder<List<Loan>>(
      future: _loansFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF5EEAD4)));
        }

        final loans = snapshot.data ?? [];

        if (loans.isEmpty) {
          return const Center(child: Text('No loans found', style: TextStyle(color: Colors.white38)));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: loans.length,
          itemBuilder: (context, index) {
            final loan = loans[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF5EEAD4),
                    child: Icon(Icons.monetization_on, color: Colors.black),
                  ),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loan.loanType,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Text(
                        loan.bankname,
                        style: const TextStyle(color: Color(0xFF5EEAD4), fontSize: 12),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      'Total Loan: JOD ${loan.amount.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white38, fontSize: 13),
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'REMAINING',
                        style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 1),
                      ),
                      Text(
                        'JOD ${loan.remainingAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Color(0xFF5EEAD4),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCardsTab() {
    return FutureBuilder<List<model_card.Card>>(
      future: _cardsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF5EEAD4)));
        }

        final cards = snapshot.data ?? [];
        if (cards.isEmpty) return const Center(child: Text('No cards found'));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final card = cards[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CardSubscriptionsPage(card: card),
                    ),
                  );
                },
                child: GlassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: const Color(0xFF5EEAD4),
                          child: const Icon(Icons.credit_card, color: Colors.black),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                card.cardHolderName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                card.cardType,
                                style: const TextStyle(color: Colors.white60, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              card.cardNumber.replaceRange(0, 12, '**** '),
                              style: const TextStyle(
                                color: Color(0xFF5EEAD4),
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "View Subs",
                              style: TextStyle(color: Colors.white38, fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDepositsTab() {
    return FutureBuilder<List<Deposits>>(
      future: _depositsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }

        final deposits = snapshot.data ?? [];

        if (deposits.isEmpty) {
          return const Center(child: Text('No deposits found'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: deposits.length,
          itemBuilder: (context, index) {
            final deposit = deposits[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF5EEAD4),
                    child: Icon(Icons.savings, color: Colors.black),
                  ),
                  title: Text(
                    deposit.bankName,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  subtitle: Text(
                    'Rate: ${deposit.rate}% | Acc: ${deposit.depositAccountNumber}',
                    style: const TextStyle(color: Colors.white60),
                  ),
                  trailing: Text(
                    'JOD ${deposit.depositAmount}',
                    style: const TextStyle(
                      color: Color(0xFF5EEAD4),
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPlaceholder(String title) {
    return Center(child: Text('$title feature coming soon', style: const TextStyle(color: Colors.grey)));
  }
}