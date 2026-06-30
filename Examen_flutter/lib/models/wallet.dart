class Wallet {
  final String phone;
  final double balance;

  Wallet({required this.phone, required this.balance});

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      phone: json['phone'] ?? json['telephone'] ?? '',
      balance: (json['balance'] ?? json['solde'] ?? 0).toDouble(),
    );
  }
}
