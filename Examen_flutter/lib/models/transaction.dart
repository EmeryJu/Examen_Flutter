class Transaction {
  final String id;
  final String type; // 'CREDIT' | 'DEBIT'
  final double amount;
  final String description;
  final String phone;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.phone,
    required this.createdAt,
  });

  bool get isCredit => type == 'CREDIT';

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id']?.toString() ?? '',
      type: json['type'] ?? 'DEBIT',
      amount: (json['amount'] ?? json['montant'] ?? 0).toDouble(),
      description: json['description'] ?? json['libelle'] ?? '',
      phone: json['phone'] ?? json['telephone'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
