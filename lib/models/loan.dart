class Loan {
  final int loanId;
  final String loanType;
  final double amount;
  final double remainingAmount;
  final String bankname;

  Loan({
    required this.loanId,
    required this.loanType,
    required this.amount,
    required this.remainingAmount,
    required this.bankname
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      loanId: json['loanId'] ?? 0,
      loanType: json['loanType'] ?? '',
      bankname: json['bankName'] ?? '',
      // Maps 'totalAmount' from API to 'amount' in UI
      amount: double.tryParse(json['totalAmount'].toString()) ?? 0.0,
      // API doesn't have remainingAmount, using total for placeholder
      remainingAmount: double.tryParse(json['totalAmount'].toString()) ?? 0.0,
    );
  }
}