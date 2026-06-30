import 'package:flutter/material.dart';
import '../../../core/services/api_service.dart';

class TransferProvider extends ChangeNotifier {
  final ApiService _api;
  TransferProvider(this._api);

  bool _isLoading = false;
  String? _error;
  bool _success = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get success => _success;

  Future<void> transfer(
      String fromPhone, String toPhone, double amount) async {
    _isLoading = true;
    _error = null;
    _success = false;
    notifyListeners();

    try {
      await _api.transfer(fromPhone, toPhone, amount);
      _success = true;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Une erreur inattendue est survenue';
    }

    _isLoading = false;
    notifyListeners();
  }

  void reset() {
    _error = null;
    _success = false;
    notifyListeners();
  }
}
