import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<dynamic> get(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } on TimeoutException {
      throw ApiException('La requête a expiré');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Impossible de joindre le serveur');
    }
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await _client
          .post(uri, headers: _headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } on TimeoutException {
      throw ApiException('La requête a expiré');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Impossible de joindre le serveur');
    }
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }

    String message = 'Erreur serveur (${response.statusCode})';
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      message = body['message'] ?? body['error'] ?? message;
    } catch (_) {}

    throw ApiException(message, statusCode: response.statusCode);
  }

  Future<Map<String, dynamic>> getBalance(String phone) async {
    final data = await get('/api/wallets/$phone/balance');
    return data as Map<String, dynamic>;
  }

  Future<List<dynamic>> getTransactions(String phone) async {
    final data = await get('/api/wallets/$phone/transactions');
    return data as List<dynamic>;
  }

  Future<Map<String, dynamic>> transfer(
      String fromPhone, String toPhone, double amount) async {
    final data = await post('/api/wallets/transfer', {
      'fromPhone': fromPhone,
      'toPhone': toPhone,
      'amount': amount,
    });
    return data as Map<String, dynamic>;
  }

  Future<List<dynamic>> getBills(String providerAndRef) async {
    final data = await get('/api/external/factures/$providerAndRef');
    return data as List<dynamic>;
  }

  Future<Map<String, dynamic>> payBill(Map<String, dynamic> payload) async {
    final data = await post('/api/wallets/pay-factures', payload);
    return data as Map<String, dynamic>;
  }
}
