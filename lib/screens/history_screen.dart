import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models.dart';
import '../theme.dart';

class HistoryScreen extends StatelessWidget {
  final List<HistoryEntry> history;
  const HistoryScreen({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Historia', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text('Uchunguzi uliohifadhiwa', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkSoft)),
        const SizedBox(height: 16),
        if (history.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Hakuna historia bado. Baada ya kuchanganua picha, matokeo yataonekana hapa.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft),
              ),
            ),
          )
        else
          ...history.map((e) {
            final conf = (e.result.confidence * 100).clamp(0, 100).toInt();
            final date = DateFormat('dd MMM yyyy, HH:mm').format(e.date);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  leading: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.tealSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.remove_red_eye_outlined, color: AppColors.teal),
                  ),
                  title: Text(e.fileName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('$date\n${e.result.label} • $conf%'),
                  isThreeLine: true,
                ),
              ),
            );
          }),
      ],
    );
  }
}
