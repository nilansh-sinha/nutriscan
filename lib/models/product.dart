class Product {
  final String barcode;
  final String name;
  final String? brands;
  final String? ingredientsText;
  final String? imageUrl;
  final Nutriments nutriments;
  final String? novaGroup; // 1-4 (4 is ultra-processed)
  final String? nutriscoreGrade; // a, b, c, d, e
  final String? ecoscoreGrade; // a, b, c, d, e
  final String? quantity;
  final List<String>? labelsTags;

  Product({
    required this.barcode,
    required this.name,
    this.brands,
    this.ingredientsText,
    this.imageUrl,
    required this.nutriments,
    this.novaGroup,
    this.nutriscoreGrade,
    this.ecoscoreGrade,
    this.quantity,
    this.labelsTags,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      barcode: json['code'] ?? json['barcode'] ?? '',
      name: json['product_name'] ?? json['name'] ?? 'Unknown Product',
      brands: json['brands'],
      ingredientsText: json['ingredients_text'],
      imageUrl: json['image_url'],
      nutriments: Nutriments.fromJson(json['nutriments'] ?? {}),
      novaGroup: json['nova_group']?.toString(),
      nutriscoreGrade: json['nutriscore_grade'],
      ecoscoreGrade: json['ecoscore_grade'],
      quantity: json['quantity'],
      labelsTags: json['labels_tags'] != null ? List<String>.from(json['labels_tags']) : [],
    );
  }

  /// Converts to JSON for caching purposes.
  Map<String, dynamic> toJson() {
    return {
      'code': barcode,
      'product_name': name,
      'brands': brands,
      'ingredients_text': ingredientsText,
      'image_url': imageUrl,
      'nutriments': nutriments.toJson(),
      'nova_group': novaGroup,
      'nutriscore_grade': nutriscoreGrade,
      'ecoscore_grade': ecoscoreGrade,
      'quantity': quantity,
      'labels_tags': labelsTags,
    };
  }
}

class Nutriments {
  final double sugar; // g per 100g
  final double fat; // g per 100g
  final double saturatedFat; // g per 100g
  final double protein; // g per 100g
  final double fiber; // g per 100g
  final double salt; // g per 100g
  final double energyKcal; // kcal per 100g

  Nutriments({
    this.sugar = 0.0,
    this.fat = 0.0,
    this.saturatedFat = 0.0,
    this.protein = 0.0,
    this.fiber = 0.0,
    this.salt = 0.0,
    this.energyKcal = 0.0,
  });

  factory Nutriments.fromJson(Map<String, dynamic> json) {
    double parse(dynamic val) {
      if (val == null) return 0.0;
      if (val is int) return val.toDouble();
      if (val is double) return val;
      if (val is String) return double.tryParse(val) ?? 0.0;
      return 0.0;
    }

    return Nutriments(
      sugar: parse(json['sugars_100g']),
      fat: parse(json['fat_100g']),
      saturatedFat: parse(json['saturated-fat_100g']),
      protein: parse(json['proteins_100g']),
      fiber: parse(json['fiber_100g']),
      salt: parse(json['salt_100g']),
      energyKcal: parse(json['energy-kcal_100g']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sugars_100g': sugar,
      'fat_100g': fat,
      'saturated-fat_100g': saturatedFat,
      'proteins_100g': protein,
      'fiber_100g': fiber,
      'salt_100g': salt,
      'energy-kcal_100g': energyKcal,
    };
  }
}
