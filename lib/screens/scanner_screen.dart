import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nutriscan/screens/result_screen.dart';
import 'package:nutriscan/services/api_service.dart';
import 'package:nutriscan/services/scan_history_service.dart';
import 'package:nutriscan/utils/health_calculator.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final ApiService _apiService = ApiService();
  final ScanHistoryService _historyService = ScanHistoryService();
  bool _isScanning = true;

  void _onDetect(BarcodeCapture capture) async {
    if (!_isScanning) return;

    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        setState(() {
          _isScanning = false;
        });

        // Show loading dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => const Center(child: CircularProgressIndicator()),
        );

        try {
          final product = await _apiService.fetchProduct(barcode.rawValue!);
          final healthScore = HealthCalculator.calculate(product);

          // Save to scan history
          await _historyService.addScan(ScanRecord(
            barcode: product.barcode,
            name: product.name,
            score: healthScore.totalScore,
            verdict: healthScore.verdict,
            imageUrl: product.imageUrl,
            scannedAt: DateTime.now(),
          ));

          if (mounted) {
            Navigator.pop(context); // Close loader
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ResultScreen(product: product),
              ),
            );
          }
        } on ProductNotFoundException {
          if (mounted) {
            Navigator.pop(context); // Close loader
            _showProductNotFoundDialog(barcode.rawValue!);
          }
        } on NetworkException catch (e) {
          if (mounted) {
            Navigator.pop(context); // Close loader
            _showError("Network error: ${e.message}. Check your connection.");
          }
        } on ServerException catch (e) {
          if (mounted) {
            Navigator.pop(context); // Close loader
            _showError("Server error (${e.statusCode}). Try again later.");
          }
        } catch (e) {
          if (mounted) {
            Navigator.pop(context); // Close loader
            _showError("Something went wrong. Please try again.");
          }
        }

        return; // Process only first valid code
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
    setState(() {
      _isScanning = true;
    });
  }

  void _showProductNotFoundDialog(String barcode) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Product Not Found"),
        content: const Text("This product is not in the database yet. You can add it on Open Food Facts."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _isScanning = true;
              });
            },
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              final url = Uri.parse("https://world.openfoodfacts.org/cgi/product.pl?type=product&code=$barcode");
              if (await canLaunchUrl(url)) {
                 await launchUrl(url, mode: LaunchMode.externalApplication);
              }
              if (mounted) {
                Navigator.pop(ctx);
                setState(() {
                  _isScanning = true;
                });
              }
            },
            child: const Text("Add to Database"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan Barcode"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: MobileScanner(
        onDetect: _onDetect,
        fit: BoxFit.cover,
        placeholderBuilder: (p0, p1) {
          return const Center(child: Text("Initializing Camera..."));
        },
        overlayBuilder: (context, constraints) {
          return Stack(
            children: [
               Center(
                 child: Container(
                   width: 250,
                   height: 250,
                   decoration: BoxDecoration(
                     border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
                     borderRadius: BorderRadius.circular(20),
                   ),
                   child: Column(
                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                       Row(
                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                         children: [
                           _corner(),
                           Transform.rotate(angle: 1.57, child: _corner()),
                         ],
                       ),
                       Row(
                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                         children: [
                           Transform.rotate(angle: -1.57, child: _corner()),
                           Transform.rotate(angle: 3.14, child: _corner()),
                         ],
                       ),
                     ],
                   )
                 ),
               ),
               Positioned(
                 bottom: 50,
                 left: 0,
                 right: 0,
                 child: Center(
                   child: Container(
                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                     decoration: BoxDecoration(
                       color: Colors.black54,
                       borderRadius: BorderRadius.circular(20),
                     ),
                     child: const Text(
                       "Point camera at a barcode",
                       style: TextStyle(color: Colors.white),
                     ),
                   ),
                 ),
               ),
            ],
          );
        },
      ),
    );
  }

  Widget _corner() {
    return Container(
      width: 30,
      height: 30,
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.green, width: 4),
          left: BorderSide(color: Colors.green, width: 4),
        ),
      ),
    );
  }
}
