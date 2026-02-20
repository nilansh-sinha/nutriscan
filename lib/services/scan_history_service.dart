import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ScanRecord {
  final String barcode;
  final String name;
  final int score;
  final String verdict;
  final String? imageUrl;
  final DateTime scannedAt;

  ScanRecord({
    required this.barcode,
    required this.name,
    required this.score,
    required this.verdict,
    this.imageUrl,
    required this.scannedAt,
  });

  Map<String, dynamic> toJson() => {
    'barcode': barcode,
    'name': name,
    'score': score,
    'verdict': verdict,
    'imageUrl': imageUrl,
    'scannedAt': scannedAt.toIso8601String(),
  };

  factory ScanRecord.fromJson(Map<String, dynamic> json) => ScanRecord(
    barcode: json['barcode'] ?? '',
    name: json['name'] ?? 'Unknown',
    score: json['score'] ?? 0,
    verdict: json['verdict'] ?? 'Unknown',
    imageUrl: json['imageUrl'],
    scannedAt: DateTime.tryParse(json['scannedAt'] ?? '') ?? DateTime.now(),
  );
}

class ScanHistoryService {
  static const String _key = 'scan_history';
  static const int _maxHistory = 20;

  /// Add a scan to history (most recent first, max 20).
  Future<void> addScan(ScanRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();

    // Remove duplicate if exists
    history.removeWhere((r) => r.barcode == record.barcode);

    // Add to front
    history.insert(0, record);

    // Trim to max
    if (history.length > _maxHistory) {
      history.removeRange(_maxHistory, history.length);
    }

    final jsonList = history.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList(_key, jsonList);
  }

  /// Get all scan history, most recent first.
  Future<List<ScanRecord>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_key) ?? [];

    return jsonList
        .map((s) {
          try {
            return ScanRecord.fromJson(jsonDecode(s));
          } catch (_) {
            return null;
          }
        })
        .whereType<ScanRecord>()
        .toList();
  }

  /// Clear all history.
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
