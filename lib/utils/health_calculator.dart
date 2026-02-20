import 'package:nutriscan/models/product.dart';
import 'package:nutriscan/services/ingredient_analyzer.dart';

class HealthScore {
  final int totalScore;
  final String verdict;
  final List<String> issues;
  final List<String> positives;
  final String colorHex;
  final String additiveLevel; // "Clean", "Moderate", "Concerning"
  final String? calorieNote;

  HealthScore({
    required this.totalScore,
    required this.verdict,
    required this.issues,
    required this.positives,
    required this.colorHex,
    required this.additiveLevel,
    this.calorieNote,
  });
}

class HealthCalculator {
  static HealthScore calculate(Product product) {
    double score = 100.0;
    List<String> issues = [];
    List<String> positives = [];
    String? calorieNote;

    final n = product.nutriments;

    // ─── PENALTIES ────────────────────────────────────────

    // Sugar
    if (n.sugar > 10.0) {
      score -= 20;
      issues.add("High Sugar (${n.sugar.toStringAsFixed(1)}g)");
    } else if (n.sugar > 5.0) {
      score -= 10;
      issues.add("Moderate Sugar (${n.sugar.toStringAsFixed(1)}g)");
    }

    // Saturated Fat
    if (n.saturatedFat > 5.0) {
      score -= 15;
      issues.add("High Saturated Fat (${n.saturatedFat.toStringAsFixed(1)}g)");
    }

    // Salt
    if (n.salt > 1.5) {
      score -= 15;
      issues.add("High Salt (${n.salt.toStringAsFixed(1)}g)");
    }

    // Ultra Processed (NOVA 4)
    if (product.novaGroup == '4') {
      score -= 25;
      issues.add("Ultra Processed (NOVA 4)");
    }

    // Calorie Density
    if (n.energyKcal > 400) {
      score -= 15;
      calorieNote = "Very calorie-dense";
      issues.add("Very High Calories (${n.energyKcal.toStringAsFixed(0)} kcal)");
    } else if (n.energyKcal > 250) {
      score -= 10;
      calorieNote = "Calorie-dense";
      issues.add("High Calories (${n.energyKcal.toStringAsFixed(0)} kcal)");
    }

    // Nutri-Score Alignment
    if (product.nutriscoreGrade != null) {
      final grade = product.nutriscoreGrade!.toLowerCase();
      if (grade == 'e') {
        score -= 10;
        issues.add("Poor Nutri-Score (E)");
      } else if (grade == 'd') {
        score -= 5;
        issues.add("Low Nutri-Score (D)");
      } else if (grade == 'a') {
        score += 5;
        positives.add("Excellent Nutri-Score (A)");
      }
    }

    // Ingredient-Based Penalties
    final ingredientAnalysis = IngredientAnalyzer.analyze(
      product.ingredientsText ?? "",
    );
    final List<String> ingredientWarnings = List<String>.from(ingredientAnalysis['warnings'] ?? []);
    final int warningCount = ingredientWarnings.length;

    if (warningCount > 0) {
      // -5 per flagged ingredient, max -20
      final penalty = (warningCount * 5).clamp(0, 20);
      score -= penalty;
      issues.add("$warningCount flagged ingredient${warningCount > 1 ? 's' : ''} detected");
    }

    // ─── BONUSES ──────────────────────────────────────────

    // Protein
    if (n.protein > 10.0) {
      score += 15;
      positives.add("High Protein (${n.protein.toStringAsFixed(1)}g)");
    } else if (n.protein > 5.0) {
      score += 10;
      positives.add("Source of Protein (${n.protein.toStringAsFixed(1)}g)");
    }

    // Fiber
    if (n.fiber > 5.0) {
      score += 15;
      positives.add("High Fiber (${n.fiber.toStringAsFixed(1)}g)");
    } else if (n.fiber > 3.0) {
      score += 10;
      positives.add("Source of Fiber (${n.fiber.toStringAsFixed(1)}g)");
    }

    // Low sugar bonus
    if (n.sugar <= 2.0 && n.sugar >= 0) {
      score += 5;
      positives.add("Very Low Sugar");
    }

    // ─── CLASSIFY ─────────────────────────────────────────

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

    // Additive level classification
    String additiveLevel;
    if (warningCount == 0) {
      additiveLevel = "Clean";
    } else if (warningCount <= 2) {
      additiveLevel = "Moderate";
    } else {
      additiveLevel = "Concerning";
    }

    return HealthScore(
      totalScore: finalScore,
      verdict: verdict,
      issues: issues,
      positives: positives,
      colorHex: color,
      additiveLevel: additiveLevel,
      calorieNote: calorieNote,
    );
  }
}
