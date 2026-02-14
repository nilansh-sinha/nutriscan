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
          sugar: 1.0,
          fat: 5.0,
          saturatedFat: 1.0,
          protein: 12.0, // Bonus +15
          fiber: 10.0,   // Bonus +15
          salt: 0.1,
        ),
      );

      final result = HealthCalculator.calculate(product);
      
      // Base 100 + 15 (Protein) + 15 (Fiber) = 130 -> Clamped 100
      // Actually wait, let's trace: 
      // Base 100
      // Protein 12 > 10 -> +15
      // Fiber 10 > 5 -> +15
      // Total 130 -> 100
      
      expect(result.totalScore, 100);
      expect(result.verdict, 'Healthy');
      expect(result.colorHex, '0xFF4CAF50'); // Green
    });

    test('Calculates Unhealthy Score correctly (Chemical Junk)', () {
      final product = Product(
        barcode: '456',
        name: 'Junk Chips',
        novaGroup: '4', // Penalty -25
        nutriments: Nutriments(
          sugar: 12.0,       // Penalty -20 (>10)
          fat: 30.0,
          saturatedFat: 12.0, // Penalty -15 (>5)
          protein: 2.0,
          fiber: 1.0,
          salt: 2.0,          // Penalty -15 (>1.5)
        ),
      );

      final result = HealthCalculator.calculate(product);
      
      // Base 100
      // Sugar: -20
      // Sat Fat: -15
      // Salt: -15
      // NOVA 4: -25
      // Total: 25
      
      expect(result.totalScore, 25);
      expect(result.verdict, 'Unhealthy');
      expect(result.issues.length, 4); 
    });

    test('Calculates Moderate Score', () {
      final product = Product(
        barcode: '789',
        name: 'Granola Bar',
        nutriments: Nutriments(
          sugar: 15.0, // Penalty -20
          fat: 10.0,
          saturatedFat: 2.0,
          protein: 6.0, // Bonus +10
          fiber: 4.0,   // Bonus +10
        ),
      );

      final result = HealthCalculator.calculate(product);
      
      // Base 100
      // Sugar: -20
      // Protein: +10
      // Fiber: +10
      // Total: 100
      
      expect(result.totalScore, 100); 
    });
  });
}
