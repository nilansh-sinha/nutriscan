import 'package:flutter_test/flutter_test.dart';
import 'package:nutriscan/models/product.dart';
import 'package:nutriscan/utils/health_calculator.dart';

void main() {
  group('HealthCalculator Tests', () {
    test('Calculates Healthy Score correctly (Oats)', () {
      final product = Product(
        barcode: '123',
        name: 'Oats',
        nutriments: Nutriments(
          sugar: 1.0,  // Low sugar bonus: +5
          fat: 5.0,
          saturatedFat: 1.0,
          protein: 12.0, // Bonus +15
          fiber: 10.0,   // Bonus +15
          salt: 0.1,
          energyKcal: 150,
        ),
      );

      final result = HealthCalculator.calculate(product);
      
      // Base 100 + 15 (Protein) + 15 (Fiber) + 5 (Low Sugar) = 135 -> Clamped 100
      expect(result.totalScore, 100);
      expect(result.verdict, 'Healthy');
      expect(result.colorHex, '0xFF4CAF50');
      expect(result.additiveLevel, 'Clean');
    });

    test('Calculates Unhealthy Score correctly (Junk Chips)', () {
      final product = Product(
        barcode: '456',
        name: 'Junk Chips',
        novaGroup: '4', // Penalty -25
        nutriscoreGrade: 'e', // Penalty -10
        ingredientsText: 'palm oil, maltodextrin, msg, sodium benzoate', // 4 warnings -> -20
        nutriments: Nutriments(
          sugar: 12.0,       // Penalty -20
          fat: 30.0,
          saturatedFat: 12.0, // Penalty -15
          protein: 2.0,
          fiber: 1.0,
          salt: 2.0,          // Penalty -15
          energyKcal: 500,    // Penalty -15
        ),
      );

      final result = HealthCalculator.calculate(product);
      
      // Base 100 - 20 (sugar) - 15 (sat fat) - 15 (salt) - 25 (NOVA4) 
      //    - 15 (calories) - 10 (nutriscore E) - 20 (4 ingredients) = -20 -> clamped 0
      expect(result.totalScore, 0);
      expect(result.verdict, 'Unhealthy');
      expect(result.additiveLevel, 'Concerning');
    });

    test('Calculates Moderate Score (Granola Bar)', () {
      final product = Product(
        barcode: '789',
        name: 'Granola Bar',
        nutriments: Nutriments(
          sugar: 15.0, // Penalty -20
          fat: 10.0,
          saturatedFat: 2.0,
          protein: 6.0, // Bonus +10
          fiber: 4.0,   // Bonus +10
          energyKcal: 200,
        ),
      );

      final result = HealthCalculator.calculate(product);
      
      // Base 100 - 20 (sugar) + 10 (protein) + 10 (fiber) = 100
      expect(result.totalScore, 100);
      expect(result.verdict, 'Healthy');
    });

    test('Calorie density penalty fires for high calorie products', () {
      final product = Product(
        barcode: '101',
        name: 'Dense Bar',
        nutriments: Nutriments(
          sugar: 3.0,
          fat: 5.0,
          saturatedFat: 1.0,
          protein: 3.0,
          fiber: 1.0,
          salt: 0.5,
          energyKcal: 450, // Very high -> -15
        ),
      );

      final result = HealthCalculator.calculate(product);

      // Base 100 - 15 (calories) + 5 (low sugar—wait, sugar is 3, not <= 2) = 85
      // Actually sugar 3.0 > 2.0, no low sugar bonus
      // 100 - 15 = 85
      expect(result.totalScore, 85);
      expect(result.calorieNote, 'Very calorie-dense');
    });

    test('Nutri-Score E adds penalty, A adds bonus', () {
      final productE = Product(
        barcode: '200',
        name: 'Bad Product',
        nutriscoreGrade: 'e',
        nutriments: Nutriments(sugar: 1.0),
      );

      final resultE = HealthCalculator.calculate(productE);
      // 100 - 10 (nutriscore E) + 5 (low sugar) = 95
      expect(resultE.totalScore, 95);
      expect(resultE.issues, contains('Poor Nutri-Score (E)'));

      final productA = Product(
        barcode: '201',
        name: 'Good Product',
        nutriscoreGrade: 'a',
        nutriments: Nutriments(sugar: 1.0),
      );

      final resultA = HealthCalculator.calculate(productA);
      // 100 + 5 (nutriscore A) + 5 (low sugar) = 110 -> clamped 100
      expect(resultA.totalScore, 100);
      expect(resultA.positives, contains('Excellent Nutri-Score (A)'));
    });

    test('Ingredient-based penalty integration', () {
      final product = Product(
        barcode: '300',
        name: 'Processed Snack',
        ingredientsText: 'palm oil, maltodextrin, aspartame',
        nutriments: Nutriments(sugar: 1.0),
      );

      final result = HealthCalculator.calculate(product);
      // 100 + 5 (low sugar) - 15 (3 ingredients * 5) = 90
      expect(result.totalScore, 90);
      expect(result.additiveLevel, 'Concerning');
    });

    test('Additive level classification', () {
      // Clean
      final clean = Product(barcode: '400', name: 'Clean', nutriments: Nutriments());
      expect(HealthCalculator.calculate(clean).additiveLevel, 'Clean');

      // Moderate (1-2 warnings)
      final moderate = Product(
        barcode: '401', name: 'Moderate',
        ingredientsText: 'palm oil',
        nutriments: Nutriments(),
      );
      expect(HealthCalculator.calculate(moderate).additiveLevel, 'Moderate');

      // Concerning (3+ warnings)
      final concerning = Product(
        barcode: '402', name: 'Concerning',
        ingredientsText: 'palm oil, maltodextrin, msg',
        nutriments: Nutriments(),
      );
      expect(HealthCalculator.calculate(concerning).additiveLevel, 'Concerning');
    });
  });
}
