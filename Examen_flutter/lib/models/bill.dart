class Bill {
  final String id;
  final String reference;
  final String provider;
  final String clientName;
  final double amount;
  final String status;

  Bill({
    required this.id,
    required this.reference,
    required this.provider,
    required this.clientName,
    required this.amount,
    required this.status,
  });

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id']?.toString() ?? '',
      reference: json['reference'] ?? json['ref'] ?? '',
      provider: json['provider'] ?? json['fournisseur'] ?? '',
      clientName: json['clientName'] ?? json['nom'] ?? json['client'] ?? '',
      amount: (json['amount'] ?? json['montant'] ?? 0).toDouble(),
      status: json['status'] ?? json['statut'] ?? '',
    );
  }
}
