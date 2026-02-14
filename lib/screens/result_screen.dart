import 'package:flutter/material.dart';
import 'package:nutriscan/models/product.dart';
import 'package:nutriscan/models/product.dart';
import 'package:nutriscan/utils/health_calculator.dart';
import 'package:nutriscan/services/ingredient_analyzer.dart';

class ResultScreen extends StatelessWidget {
  final Product product;

  const ResultScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final healthScore = HealthCalculator.calculate(product);
    final color = Color(int.parse(healthScore.colorHex));
    final ingredientAnalysis = IngredientAnalyzer.analyze(product.ingredientsText ?? "");
    final List<String> ingredientWarnings = ingredientAnalysis['warnings'];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Analysis Result"),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Product Header
            if (product.imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(product.imageUrl!, height: 200, fit: BoxFit.cover),
              ),
            const SizedBox(height: 20),
            Text(
              product.name,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            if (product.brands != null)
              Text(
                product.brands!,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey,
                ),
              ),
            const SizedBox(height: 20),

            // Quality Scores
            Container(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C2C),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  if (product.nutriscoreGrade != null)
                    _buildScoreBadge("Nutri-Score", product.nutriscoreGrade!.toUpperCase(), _getNutriScoreColor(product.nutriscoreGrade!)),
                  if (product.novaGroup != null)
                    _buildScoreBadge("NOVA", product.novaGroup!, _getNovaColor(product.novaGroup!)),
                  if (product.ecoscoreGrade != null)
                    _buildScoreBadge("Eco-Score", product.ecoscoreGrade!.toUpperCase(), Colors.green),
                  if (product.labelsTags != null && product.labelsTags!.any((l) => l.contains('fssai')))
                     _buildScoreBadge("FSSAI", "Verified", Colors.orange),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Score Card
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: color.withOpacity(0.3), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 5,
                  )
                ],
              ),
              child: Column(
                children: [
                  Text(
                    "${healthScore.totalScore}/100",
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w900,
                      color: color,
                    ),
                  ),
                  Text(
                    healthScore.verdict.toUpperCase(),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
             const SizedBox(height: 30),

            // Positives & Negatives
            if (healthScore.issues.isNotEmpty) ...[
              _buildSectionTitle(context, "⚠️ Issues", Colors.redAccent),
              ...healthScore.issues.map((e) => _buildListItem(e, Icons.warning_amber_rounded, Colors.redAccent)),
              const SizedBox(height: 20),
            ],

            if (healthScore.positives.isNotEmpty) ...[
              _buildSectionTitle(context, "✅ Benefits", Colors.greenAccent),
              ...healthScore.positives.map((e) => _buildListItem(e, Icons.check_circle_outline, Colors.greenAccent)),
              const SizedBox(height: 20),
            ],

            // Nutrition Facts
            _buildSectionTitle(context, "Nutrition Per 100g", Colors.white),
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                 color: const Color(0xFF1E1E1E),
                 borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                   _buildNutrientRow("Energy", "${product.nutriments.energyKcal} kcal"),
                   _buildNutrientRow("Fat", "${product.nutriments.fat} g"),
                   _buildNutrientRow("Saturated Fat", "${product.nutriments.saturatedFat} g"),
                   _buildNutrientRow("Sugars", "${product.nutriments.sugar} g"),
                   _buildNutrientRow("Protein", "${product.nutriments.protein} g"),
                   _buildNutrientRow("Salt", "${product.nutriments.salt} g"),
                ],
              ),
            ),
             const SizedBox(height: 30),

            // Ingredients
             if (product.ingredientsText != null && product.ingredientsText!.isNotEmpty) ...[
               _buildSectionTitle(context, "Ingredients", Colors.white),
               
               // Ingredient Intelligence UI
               if (ingredientWarnings.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.psychology_alt, color: Colors.orange), // Smart icon
                            const SizedBox(width: 8),
                            Text(
                              "Ingredient Intelligence",
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange[300]),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...ingredientWarnings.map((w) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.close, size: 14, color: Colors.red),
                              const SizedBox(width: 6),
                              Expanded(child: Text(w, style: const TextStyle(fontSize: 13, color: Colors.white70))),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ),
               ],

               const SizedBox(height: 10),
               Text(
                 product.ingredientsText!,
                 style: const TextStyle(color: Colors.grey, height: 1.5),
               ),
             ],
             const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, Color color) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildListItem(String text, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildScoreBadge(String label, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Color _getNutriScoreColor(String grade) {
    switch (grade.toLowerCase()) {
      case 'a': return Colors.green;
      case 'b': return Colors.lightGreen;
      case 'c': return Colors.yellow;
      case 'd': return Colors.orange;
      case 'e': return Colors.red;
      default: return Colors.grey;
    }
  }

  Color _getNovaColor(String group) {
    switch (group) {
      case '1': return Colors.green;
      case '2': return Colors.yellow;
      case '3': return Colors.orange;
      case '4': return Colors.red;
      default: return Colors.grey;
    }
  }
}
