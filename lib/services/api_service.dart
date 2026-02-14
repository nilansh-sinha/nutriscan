import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nutriscan/models/product.dart';

class ApiService {
  static const String _baseUrl = 'https://world.openfoodfacts.org/api/v0/product';

  Future<Product?> fetchProduct(String barcode) async {
    final url = Uri.parse('$_baseUrl/$barcode.json');
    
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 1) {
          return Product.fromJson(data['product']);
        } else {
          // Product not found in database
          return null;
        }
      } else {
        throw Exception('Failed to load product');
      }
    } catch (e) {
      throw Exception('Error fetching product: $e');
    }
  }
}
