import 'dart:io';

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';

class ResultsScreen extends StatelessWidget {
  final AnalyzeResult? result;
  final File? image;
  final bool isAnalyzing;

  const ResultsScreen({super.key, required this.result, required this.image, required this.isAnalyzing});

  @override
  Widget build(BuildContext context) {
    if (isAnalyzing) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Inachanganua picha...', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              Text('Mfumo wa Optsam Fundus unachambua picha yako.'),
            ],
          ),
        ),
      );
    }

    if (result == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Matokeo', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Hakuna matokeo bado. Chagua picha kwenye kichupo cha Chunguza kisha uchanganue.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final r = result!;
    final conf = (r.confidence * 100).clamp(0, 100).toInt();
    final severity = _severityLabel(r.label);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Matokeo', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 14),
        if (image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.file(image!, height: 180, width: double.infinity, fit: BoxFit.cover),
          ),
        if (image != null) const SizedBox(height: 14),
        Card(
          color: AppColors.tealSoft,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MATOBO YA UCHUNGUZI', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.tealDark, letterSpacing: 1)),
                const SizedBox(height: 8),
                Text(severity, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.tealDark)),
                const SizedBox(height: 6),
                Text('Uhakika: $conf%', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                if (r.description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(r.description, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.ink)),
                ],
                if (r.recommendation.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text('Ushauri: ${r.recommendation}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Uwezekano wa matokeo', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                if (r.probabilities.isEmpty)
                  _ProbRow(label: r.label, value: r.confidence)
                else
                  ...r.probabilities.entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ProbRow(label: e.key, value: e.value > 1 ? e.value / 100 : e.value),
                      )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF0ECE2),
            borderRadius: BorderRadius.circular(10),
            border: const Border(left: BorderSide(color: AppColors.teal, width: 3)),
          ),
          child: Text(
            'Onyo: Matokeo haya ni msaada wa uchunguzi tu. Siyo utambuzi wa mwisho wa kitabibu.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkSoft),
          ),
        ),
      ],
    );
  }

  String _severityLabel(String raw) {
    final v = raw.toLowerCase();
    if (v.contains('no') && v.contains('dr')) return 'Hakuna DR';
    if (v.contains('mild')) return 'Mild NPDR';
    if (v.contains('moderate')) return 'Moderate NPDR';
    if (v.contains('severe')) return 'Severe NPDR';
    if (v.contains('proliferative')) return 'Proliferative DR';
    return raw;
  }
}

class _ProbRow extends StatelessWidget {
  final String label;
  final double value;
  const _ProbRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final pct = (value * 100).clamp(0, 100);
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
            Text('${pct.toInt()}%', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(value: pct / 100, minHeight: 8, backgroundColor: const Color(0xFFECE7DB), color: AppColors.teal),
        ),
      ],
    );
  }
}
