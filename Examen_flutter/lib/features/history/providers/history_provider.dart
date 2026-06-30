import 'package:flutter/material.dart';
import '../../../core/services/api_service.dart';
import '../../../models/transaction.dart';

class HistoryProvider extends ChangeNotifier {
  final ApiService _api;
  HistoryProvider(this._api);

  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load(String phone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _api.getTransactions(phone);
      _transactions = data
          .map((e) => Transaction.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Erreur lors du chargement';
    }

    _isLoading = false;
    notifyListeners();
  }
}
