class Account {
  final int accId;
  final String accountType;
  final String accountNickname;
  final String bankName;
  final double balance;

  Account({
    required this.accId,
    required this.accountType,
    required this.accountNickname,
    required this.bankName,
    required this.balance,
  });

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      accId: json['accId'] ?? 0,
      accountType: json['accountType'] ?? '',
      accountNickname: json['accountNickname'] ?? '',
      bankName: json['bankName'] ?? 'Unknown Bank',
      balance: double.tryParse(json['balance'].toString()) ?? 0.0,
    );
  }
}