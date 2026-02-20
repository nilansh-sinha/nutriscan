import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nutriscan/models/product.dart';

class CacheService {
  static const String _cachePrefix = 'product_cache_';
  static const String _cacheTimePrefix = 'product_cache_time_';
  static const Duration _ttl = Duration(hours: 24);

  /// Returns a cached Product if available and not expired, otherwise null.
  Future<Product?> getCachedProduct(String barcode) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('$_cachePrefix$barcode');
    final cachedTime = prefs.getInt('$_cacheTimePrefix$barcode');

    if (cached == null || cachedTime == null) return null;

    final cacheDate = DateTime.fromMillisecondsSinceEpoch(cachedTime);
    if (DateTime.now().difference(cacheDate) > _ttl) {
      // Expired — remove stale data
      await prefs.remove('$_cachePrefix$barcode');
      await prefs.remove('$_cacheTimePrefix$barcode');
      return null;
    }

    try {
      final json = jsonDecode(cached);
      return Product.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  /// Caches the raw product JSON keyed by barcode with a timestamp.
  Future<void> cacheProduct(String barcode, Map<String, dynamic> productJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_cachePrefix$barcode', jsonEncode(productJson));
    await prefs.setInt('$_cacheTimePrefix$barcode', DateTime.now().millisecondsSinceEpoch);
  }

  /// Clears all cached product data.
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where(
      (k) => k.startsWith(_cachePrefix) || k.startsWith(_cacheTimePrefix),
    );
    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}
