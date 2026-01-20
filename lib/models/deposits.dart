class Deposits {
  final int depositId;
  final String depositAmount;
  final double rate;
  final String endDate; // Changed to String to match "2030/10/10"
  final String bankName;
  final String depositAccountNumber;

  Deposits({
    required this.depositId,
    required this.depositAmount,
    required this.rate,
    required this.endDate,
    required this.bankName,
    required this.depositAccountNumber,
  });

  factory Deposits.fromJson(Map<String, dynamic> json) {
    return Deposits(
      depositId: json['depositId'] ?? 0,
      depositAmount: json['depositAmount'].toString(),
      rate: double.tryParse(json['rate'].toString()) ?? 0.0,
      endDate: json['endDate'] ?? '',
      bankName: json['bankName'] ?? '',
      depositAccountNumber: json['depositAccountNumber'] ?? '',
    );
  }
}