import 'package:flutter/material.dart';

import '../theme.dart';

class SettingsScreen extends StatelessWidget {
  final bool isDark;
  final VoidCallback onToggleDark;
  final VoidCallback onClearHistory;

  const SettingsScreen({super.key, required this.isDark, required this.onToggleDark, required this.onClearHistory});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Zaidi', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            value: isDark,
            onChanged: (_) => onToggleDark(),
            title: const Text('Dark mode', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('Washa mwonekano wa giza.'),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kuhusu Optsam Fundus', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  'Programu ya uchunguzi wa retina kwa kutumia akili ya Optsam Fundus (API: retinaai-pro-api.onrender.com).',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft),
                ),
                const SizedBox(height: 8),
                Text(
                  'Matokeo ni msaada wa uchunguzi, si utambuzi wa mwisho.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Historia', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('Futa historia yote iliyohifadhiwa.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkSoft)),
                TextButton(onPressed: onClearHistory, child: const Text('Futa historia')),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Toleo 1.0.0', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkFaint)),
      ],
    );
  }
}
