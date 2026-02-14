import 'package:nutriscan/models/product.dart';

class HealthScore {
  final int totalScore;
  final String verdict;
  final List<String> issues; // Negative points
  final List<String> positives; // Positive points
  final String colorHex; // For UI

  HealthScore({
    required this.totalScore,
    required this.verdict,
    required this.issues,
    required this.positives,
    required this.colorHex,
  });
}

class HealthCalculator {
  static HealthScore calculate(Product product) {
    double score = 100.0;
    List<String> issues = [];
    List<String> positives = [];

    final n = product.nutriments;
    
    // --- PENALTIES ---
    
    // High Sugar (>10g is a reasonable threshold for snacks, stricter for drinks)
    if (n.sugar > 10.0) {
      score -= 20;
      issues.add("High Sugar (${n.sugar}g)");
    } else if (n.sugar > 5.0) {
      score -= 10;
      issues.add("Moderate Sugar");
    }

    // High Fat and Trans Fat (using saturated fat as proxy if trans fat not explicitly separate in basic OFF nutes often)
    // Note: OFF often has 'trans_fat_100g' but it's frequently missing. We'll check saturated as a proxy for "bad fats" generally here for MVP.
    if (n.saturatedFat > 5.0) {
       score -= 15;
       issues.add("High Saturated Fat (${n.saturatedFat}g)");
    }
    
    // Salt/Sodium
    if (n.salt > 1.5) {
      score -= 15;
      issues.add("High Salt (${n.salt}g)");
    }

    // Ultra Processed (NOVA 4)
    if (product.novaGroup == '4') {
      score -= 25;
      issues.add("Ultra Processed (NOVA 4)");
    }

    // --- BONUSES ---

    // Protein
    if (n.protein > 10.0) {
      score += 15;
      positives.add("High Protein (${n.protein}g)");
    } else if (n.protein > 5.0) {
      score += 10;
      positives.add("Source of Protein");
    }

    // Fiber
    if (n.fiber > 5.0) {
      score += 15;
      positives.add("High Fiber (${n.fiber}g)");
    } else if (n.fiber > 3.0) {
      score += 10;
      positives.add("Source of Fiber");
    }

    // Clamp score 0-100
    if (score < 0) score = 0;
    if (score > 100) score = 100;

    int finalScore = score.round();
    String verdict;
    String color;

    if (finalScore >= 80) {
      verdict = "Healthy";
      color = "0xFF4CAF50"; // Green
    } else if (finalScore >= 50) {
      verdict = "Moderate";
      color = "0xFFFFC107"; // Amber
    } else {
      verdict = "Unhealthy";
      color = "0xFFF44336"; // Red
    }

    return HealthScore(
      totalScore: finalScore,
      verdict: verdict,
      issues: issues,
      positives: positives,
      colorHex: color,
    );
  }
}
