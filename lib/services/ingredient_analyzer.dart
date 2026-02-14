class IngredientAnalyzer {
  
  // Known risky ingredients
  static const List<String> _hiddenSugars = [
    'maltodextrin', 'dextrose', 'glucose syrup', 'high fructose corn syrup', 'corn syrup', 'cane sugar', 'invert sugar'
  ];

  static const List<String> _additives = [
    'ins 621', 'msg', 'monosodium glutamate', // Flavor enhancers
    'ins 211', 'sodium benzoate', // Preservatives
    'ins 250', 'sodium nitrite',
    'aspartame', 'sucralose', 'saccharin' // Artificial sweeteners
  ];

  static const List<String> _unhealthyFats = [
    'palm oil', 'hydrogenated vegetable oil', 'trans fat', 'shortening', 'margarine'
  ];

  static Map<String, dynamic> analyze(String ingredientsText) {
    if (ingredientsText.isEmpty) return {'warnings': [], 'verdict': 'No data'};

    List<String> detectedWarnings = [];
    String lowerText = ingredientsText.toLowerCase();

    // Check Sugars
    for (var sugar in _hiddenSugars) {
      if (lowerText.contains(sugar)) {
        detectedWarnings.add("Hidden Sugar: ${sugar.toUpperCase()}");
      }
    }

    // Check Additives
    for (var additive in _additives) {
      if (lowerText.contains(additive)) {
        detectedWarnings.add("Additive: ${additive.toUpperCase()}");
      }
    }

    // Check Fats
    for (var fat in _unhealthyFats) {
      if (lowerText.contains(fat)) {
        detectedWarnings.add("Unhealthy Fat: ${fat.toUpperCase()}");
      }
    }

    return {
      'hasIssues': detectedWarnings.isNotEmpty,
      'warnings': detectedWarnings,
      'count': detectedWarnings.length,
    };
  }
}
