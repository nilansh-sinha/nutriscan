import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:nutriscan/models/product.dart';
import 'package:nutriscan/services/cache_service.dart';

// --- Typed Errors ---
class ProductNotFoundException implements Exception {
  final String barcode;
  ProductNotFoundException(this.barcode);
  @override
  String toString() => 'Product "$barcode" not found in database.';
}

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
  @override
  String toString() => 'Network error: $message';
}

class ServerException implements Exception {
  final int statusCode;
  ServerException(this.statusCode);
  @override
  String toString() => 'Server error (HTTP $statusCode)';
}

class ApiService {
  static const String _baseUrl = 'https://world.openfoodfacts.org/api/v2/product';
  static const Duration _timeout = Duration(seconds: 10);
  static const int _maxRetries = 1;
  static const Duration _retryDelay = Duration(seconds: 2);

  static const Map<String, String> _headers = {
    'User-Agent': 'NutriScan/1.0 (Flutter; contact@nutriscan.app)',
  };

  final CacheService _cacheService = CacheService();

  /// Fetch a product by barcode. Checks cache first, then API with retry.
  Future<Product> fetchProduct(String barcode) async {
    // 1. Check cache first
    final cached = await _cacheService.getCachedProduct(barcode);
    if (cached != null) return cached;

    // 2. Fetch from API with retry
    Exception? lastException;
    for (int attempt = 0; attempt <= _maxRetries; attempt++) {
      try {
        return await _doFetch(barcode);
      } on ProductNotFoundException {
        rethrow;
      } on ServerException {
        rethrow;
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        if (attempt < _maxRetries) {
          await Future.delayed(_retryDelay);
        }
      }
    }

    throw NetworkException(lastException?.toString() ?? 'Unknown error after retries');
  }

  Future<Product> _doFetch(String barcode) async {
    final url = Uri.parse('$_baseUrl/$barcode.json');

    try {
      final response = await http
          .get(url, headers: _headers)
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 1 || data['status'] == 'found') {
          final productJson = data['product'] as Map<String, dynamic>;
          final product = Product.fromJson(productJson);

          // Cache the result
          await _cacheService.cacheProduct(barcode, productJson);

          return product;
        } else {
          throw ProductNotFoundException(barcode);
        }
      } else if (response.statusCode >= 500) {
        throw ServerException(response.statusCode);
      } else {
        throw ProductNotFoundException(barcode);
      }
    } on TimeoutException {
      throw NetworkException('Request timed out');
    } on http.ClientException catch (e) {
      throw NetworkException(e.message);
    }
  }
}
