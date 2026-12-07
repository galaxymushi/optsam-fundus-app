class AnalyzeResult {
  final String label;
  final double confidence;
  final String description;
  final String recommendation;
  final Map<String, double> probabilities;
  final String? rejectionReason;
  final List<String> warnings;

  AnalyzeResult({
    required this.label,
    required this.confidence,
    required this.description,
    required this.recommendation,
    required this.probabilities,
    this.rejectionReason,
    this.warnings = const [],
  });

  factory AnalyzeResult.fromJson(Map<String, dynamic> json) {
    final probs = <String, double>{};
    final rawProbs = json['probabilities'];
    if (rawProbs is Map) {
      for (final entry in rawProbs.entries) {
        final v = entry.value;
        probs[entry.key.toString()] = v is num ? v.toDouble() : 0.0;
      }
    }
    final preds = json['predictions'];
    if (probs.isEmpty && preds is List) {
      for (final p in preds) {
        if (p is Map) {
          final label = (p['label'] ?? '').toString();
          final conf = p['confidence'] ?? p['probability'] ?? 0;
          if (label.isNotEmpty) probs[label] = conf is num ? conf.toDouble() : 0.0;
        }
      }
    }

    final warnings = <String>[];
    final rawWarnings = json['warnings'];
    if (rawWarnings is List) {
      for (final w in rawWarnings) {
        warnings.add(w.toString());
      }
    }

    final confRaw = json['confidence'];
    double conf = confRaw is num ? confRaw.toDouble() : 0.0;
    // Normalize 0-100 to 0-1
    if (conf > 1) conf = conf / 100.0;

    return AnalyzeResult(
      label: (json['label'] ?? json['prediction'] ?? json['grade'] ?? 'Unknown').toString(),
      confidence: conf,
      description: (json['description'] ?? json['message'] ?? '').toString(),
      recommendation: (json['recommendation'] ?? '').toString(),
      probabilities: probs,
      rejectionReason: json['rejection_reason']?.toString(),
      warnings: warnings,
    );
  }
}

class HistoryEntry {
  final String fileName;
  final DateTime date;
  final AnalyzeResult result;
  final String? imagePath;

  HistoryEntry({
    required this.fileName,
    required this.date,
    required this.result,
    this.imagePath,
  });
}
