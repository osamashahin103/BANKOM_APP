class Card {
  final String cardNumber;
  final String cardType;
  final String cardHolderName; // Maps to issuerBank or custom

  Card({
    required this.cardNumber,
    required this.cardType,
    required this.cardHolderName,
  });

  factory Card.fromJson(Map<String, dynamic> json) {
    return Card(
      cardNumber: json['cardNumber'] ?? '',
      cardType: json['cardType'] ?? '',
      cardHolderName: json['issuerBank'] ?? 'Bank User',
    );
  }
}