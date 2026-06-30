import 'package:flutter/material.dart';
import '../../../models/transaction.dart';
import '../../../core/utils/formatters.dart';

class TransactionItem extends StatelessWidget {
  final Transaction transaction;

  const TransactionItem({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    final color =
        isCredit ? const Color(0xFF2E7D32) : const Color(0xFFC62828);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isCredit
              ? const Color(0xFFE8F5E9)
              : const Color(0xFFFFEBEE),
          child: Icon(
            isCredit ? Icons.arrow_downward : Icons.arrow_upward,
            color: color,
            size: 18,
          ),
        ),
        title: Text(transaction.description,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (transaction.phone.isNotEmpty)
              Text(transaction.phone,
                  style:
                      const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(Formatters.date(transaction.createdAt),
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
        isThreeLine: transaction.phone.isNotEmpty,
        trailing: Text(
          '${isCredit ? '+' : '-'} ${Formatters.amount(transaction.amount)}',
          style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 13),
        ),
      ),
    );
  }
}
