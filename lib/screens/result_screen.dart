import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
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
    final List<String> ingredientWarnings = List<String>.from(ingredientAnalysis['warnings'] ?? []);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Analysis Result"),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () => _shareResult(healthScore),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushReplacementNamed(context, '/scanner');
        },
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text("Scan Another"),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // ─── Product Header with Gradient ───
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: 0.15),
                    const Color(0xFF121212),
                  ],
                ),
              ),
              child: Column(
                children: [
                  if (product.imageUrl != null && product.imageUrl!.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.network(
                        product.imageUrl!,
                        height: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 100,
                          color: Colors.grey[800],
                          child: const Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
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
                        color: Colors.grey[400],
                      ),
                    ),
                  if (product.quantity != null && product.quantity!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(product.quantity!, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ─── Quality Score Badges ───
            Container(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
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
                  _buildScoreBadge(
                    "Additives",
                    healthScore.additiveLevel == "Clean" ? "✓" : healthScore.additiveLevel == "Moderate" ? "!" : "✗",
                    healthScore.additiveLevel == "Clean" ? Colors.green : healthScore.additiveLevel == "Moderate" ? Colors.orange : Colors.red,
                  ),
                  if (product.labelsTags != null && product.labelsTags!.any((l) => l.contains('fssai')))
                    _buildScoreBadge("FSSAI", "✓", Colors.orange),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // ─── Animated Circular Score Gauge ───
            _AnimatedScoreGauge(
              score: healthScore.totalScore,
              verdict: healthScore.verdict,
              color: color,
            ),
            if (healthScore.calorieNote != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  healthScore.calorieNote!,
                  style: TextStyle(color: Colors.grey[500], fontSize: 13),
                ),
              ),
            const SizedBox(height: 30),

            // ─── Issues ───
            if (healthScore.issues.isNotEmpty) ...[
              _buildSectionTitle(context, "⚠️ Issues", Colors.redAccent),
              ...healthScore.issues.map((e) => _buildListItem(e, Icons.warning_amber_rounded, Colors.redAccent)),
              const SizedBox(height: 20),
            ],

            // ─── Benefits ───
            if (healthScore.positives.isNotEmpty) ...[
              _buildSectionTitle(context, "✅ Benefits", Colors.greenAccent),
              ...healthScore.positives.map((e) => _buildListItem(e, Icons.check_circle_outline, Colors.greenAccent)),
              const SizedBox(height: 20),
            ],

            // ─── Nutrient Bar Charts ───
            _buildSectionTitle(context, "Nutrition Per 100g", Colors.white),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  _NutrientBar(label: "Energy", value: product.nutriments.energyKcal, unit: "kcal", max: 600, thresholdLow: 150, thresholdHigh: 400),
                  _NutrientBar(label: "Sugars", value: product.nutriments.sugar, unit: "g", max: 30, thresholdLow: 5, thresholdHigh: 10),
                  _NutrientBar(label: "Fat", value: product.nutriments.fat, unit: "g", max: 40, thresholdLow: 5, thresholdHigh: 15),
                  _NutrientBar(label: "Sat. Fat", value: product.nutriments.saturatedFat, unit: "g", max: 20, thresholdLow: 2, thresholdHigh: 5),
                  _NutrientBar(label: "Protein", value: product.nutriments.protein, unit: "g", max: 30, thresholdLow: 5, thresholdHigh: 10, invert: true),
                  _NutrientBar(label: "Fiber", value: product.nutriments.fiber, unit: "g", max: 15, thresholdLow: 3, thresholdHigh: 5, invert: true),
                  _NutrientBar(label: "Salt", value: product.nutriments.salt, unit: "g", max: 5, thresholdLow: 0.5, thresholdHigh: 1.5),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // ─── Ingredients ───
            if (product.ingredientsText != null && product.ingredientsText!.isNotEmpty) ...[
              _buildSectionTitle(context, "Ingredients", Colors.white),

              if (ingredientWarnings.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.psychology_alt, color: Colors.orange),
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
            // Bottom padding for FAB
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  void _shareResult(HealthScore healthScore) {
    final buffer = StringBuffer();
    buffer.writeln("🔬 NutriScan Analysis: ${product.name}");
    if (product.brands != null) buffer.writeln("Brand: ${product.brands}");
    buffer.writeln("");
    buffer.writeln("🏆 Health Score: ${healthScore.totalScore}/100 — ${healthScore.verdict}");
    buffer.writeln("📊 Additives: ${healthScore.additiveLevel}");
    if (healthScore.issues.isNotEmpty) {
      buffer.writeln("");
      buffer.writeln("⚠️ Issues:");
      for (final issue in healthScore.issues) {
        buffer.writeln("  • $issue");
      }
    }
    if (healthScore.positives.isNotEmpty) {
      buffer.writeln("");
      buffer.writeln("✅ Benefits:");
      for (final pos in healthScore.positives) {
        buffer.writeln("  • $pos");
      }
    }
    buffer.writeln("");
    buffer.writeln("Scanned with NutriScan 🥗");

    Share.share(buffer.toString());
  }

  Widget _buildSectionTitle(BuildContext context, String title, Color color) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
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
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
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
            color: color.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Text(
            value,
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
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

// ─── Animated Circular Score Gauge ─────────────────────────

class _AnimatedScoreGauge extends StatelessWidget {
  final int score;
  final String verdict;
  final Color color;

  const _AnimatedScoreGauge({
    required this.score,
    required this.verdict,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score / 100.0),
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeOutCubic,
      builder: (context, progress, child) {
        return Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.1),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            children: [
              SizedBox(
                width: 160,
                height: 160,
                child: CustomPaint(
                  painter: _GaugePainter(
                    progress: progress,
                    color: color,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "${(progress * 100).round()}",
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: color,
                          ),
                        ),
                        Text(
                          "/ 100",
                          style: TextStyle(
                            fontSize: 16,
                            color: color.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                verdict.toUpperCase(),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  _GaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Background arc
    final bgPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.2)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * 0.75,       // Start at ~135°
      math.pi * 1.5,         // Sweep 270°
      false,
      bgPaint,
    );

    // Foreground arc
    final fgPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi * 0.75,
        endAngle: math.pi * 0.75,
        colors: [color.withValues(alpha: 0.4), color],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * 0.75,
      math.pi * 1.5 * progress,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

// ─── Nutrient Progress Bar ─────────────────────────────────

class _NutrientBar extends StatelessWidget {
  final String label;
  final double value;
  final String unit;
  final double max;
  final double thresholdLow;
  final double thresholdHigh;
  final bool invert; // If true, higher is better (protein, fiber)

  const _NutrientBar({
    required this.label,
    required this.value,
    required this.unit,
    required this.max,
    required this.thresholdLow,
    required this.thresholdHigh,
    this.invert = false,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = (value / max).clamp(0.0, 1.0);

    Color barColor;
    if (invert) {
      barColor = value >= thresholdHigh ? Colors.green : value >= thresholdLow ? Colors.orange : Colors.redAccent;
    } else {
      barColor = value <= thresholdLow ? Colors.green : value <= thresholdHigh ? Colors.orange : Colors.redAccent;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 13)),
          ),
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: fraction),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutCubic,
              builder: (context, animValue, _) {
                return Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: animValue,
                    child: Container(
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: barColor.withValues(alpha: 0.4),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 65,
            child: Text(
              "${value.toStringAsFixed(1)} $unit",
              style: TextStyle(fontWeight: FontWeight.bold, color: barColor, fontSize: 13),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
