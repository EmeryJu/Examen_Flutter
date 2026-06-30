import 'package:flutter/material.dart';
import '../../../core/services/api_service.dart';
import '../../../models/transaction.dart';

class DashboardProvider extends ChangeNotifier {
  final ApiService _api;
  DashboardProvider(this._api);

  double? _balance;
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  double? get balance => _balance;
  List<Transaction> get recentTransactions => _transactions.take(5).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load(String phone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final balData = await _api.getBalance(phone);
      _balance =
          (balData['balance'] ?? balData['solde'] ?? 0).toDouble();

      final txData = await _api.getTransactions(phone);
      _transactions = txData
          .map((e) => Transaction.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Une erreur inattendue est survenue';
    }

    _isLoading = false;
    notifyListeners();
  }

  void reset() {
    _balance = null;
    _transactions = [];
    _error = null;
    notifyListeners();
  }
}
