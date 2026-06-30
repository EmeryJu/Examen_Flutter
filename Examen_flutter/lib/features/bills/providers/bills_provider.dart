import 'package:flutter/material.dart';
import '../../../core/services/api_service.dart';
import '../../../models/bill.dart';

class BillsProvider extends ChangeNotifier {
  final ApiService _api;
  BillsProvider(this._api);

  static const providers = ['SENELEC', 'WOYAFAL', 'RAPIDO', 'ISM'];

  String _selectedProvider = 'SENELEC';
  List<Bill> _bills = [];
  final Set<String> _selectedIds = {};
  bool _isLoading = false;
  String? _error;
  bool _paySuccess = false;

  String get selectedProvider => _selectedProvider;
  List<Bill> get bills => _bills;
  Set<String> get selectedIds => Set.unmodifiable(_selectedIds);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get paySuccess => _paySuccess;

  List<Bill> get selectedBills =>
      _bills.where((b) => _selectedIds.contains(b.id)).toList();

  double get totalSelected =>
      selectedBills.fold(0.0, (sum, b) => sum + b.amount);

  bool get allSelected =>
      _bills.isNotEmpty && _selectedIds.length == _bills.length;

  void selectProvider(String p) {
    if (_selectedProvider == p) return;
    _selectedProvider = p;
    _bills = [];
    _selectedIds.clear();
    _error = null;
    notifyListeners();
  }

  void toggleBill(String id) {
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
    } else {
      _selectedIds.add(id);
    }
    notifyListeners();
  }

  void toggleAll() {
    if (allSelected) {
      _selectedIds.clear();
    } else {
      _selectedIds.addAll(_bills.map((b) => b.id));
    }
    notifyListeners();
  }

  Future<void> loadBills(String reference) async {
    _isLoading = true;
    _error = null;
    _selectedIds.clear();
    notifyListeners();

    try {
      final data =
          await _api.getBills('$_selectedProvider/$reference');
      _bills = data
          .map((e) => Bill.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _error = e.message;
      _bills = [];
    } catch (_) {
      _error = 'Erreur lors du chargement des factures';
      _bills = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> paySelected(String fromPhone) async {
    if (_selectedIds.isEmpty) return false;

    _isLoading = true;
    _error = null;
    _paySuccess = false;
    notifyListeners();

    try {
      final toPayBills = selectedBills;
      await _api.payBill({
        'fromPhone': fromPhone,
        'provider': _selectedProvider,
        'factures': toPayBills
            .map((b) => {
                  'id': b.id,
                  'reference': b.reference,
                  'amount': b.amount,
                })
            .toList(),
      });
      _paySuccess = true;
      _bills.removeWhere((b) => _selectedIds.contains(b.id));
      _selectedIds.clear();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Erreur lors du paiement';
    }

    _isLoading = false;
    notifyListeners();
    return _paySuccess;
  }

  void resetStatus() {
    _paySuccess = false;
    _error = null;
    notifyListeners();
  }
}
