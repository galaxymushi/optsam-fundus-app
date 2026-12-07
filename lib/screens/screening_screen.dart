import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
import '../models.dart';
import '../theme.dart';

class ScreeningScreen extends StatefulWidget {
  final bool isAnalyzing;
  final ValueChanged<bool> onAnalyzingChanged;
  final void Function(AnalyzeResult result, File? image, String fileName) onResult;

  const ScreeningScreen({
    super.key,
    required this.isAnalyzing,
    required this.onAnalyzingChanged,
    required this.onResult,
  });

  @override
  State<ScreeningScreen> createState() => _ScreeningScreenState();
}

class _ScreeningScreenState extends State<ScreeningScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _image;
  String? _error;
  bool _apiReady = false;
  bool _checkingApi = true;

  @override
  void initState() {
    super.initState();
    _checkApi();
  }

  Future<void> _checkApi() async {
    setState(() => _checkingApi = true);
    final ok = await OptsamApi.checkHealth();
    if (!mounted) return;
    setState(() {
      _apiReady = ok;
      _checkingApi = false;
    });
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final x = await _picker.pickImage(source: source, imageQuality: 92, maxWidth: 1800);
      if (x == null) return;
      setState(() {
        _image = File(x.path);
        _error = null;
      });
    } catch (e) {
      setState(() => _error = 'Imeshindikana kuchagua picha.');
    }
  }

  Future<void> _analyze() async {
    if (_image == null) {
      setState(() => _error = 'Tafadhali chagua picha ya fundus kwanza.');
      return;
    }
    widget.onAnalyzingChanged(true);
    setState(() => _error = null);
    try {
      final result = await OptsamApi.analyzeImage(_image!);
      if (!mounted) return;
      widget.onResult(result, _image, _image!.uri.pathSegments.last);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) widget.onAnalyzingChanged(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Optsam Fundus', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 2),
                  Text('Uchunguzi wa Retina', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkSoft)),
                ],
              ),
            ),
            _StatusPill(ready: _apiReady, checking: _checkingApi),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Picha ya Retina', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('Piga picha au chagua picha ya fundus kwa uchunguzi.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft)),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_upload_outlined, size: 34, color: AppColors.teal),
                      const SizedBox(height: 8),
                      Text('Ongeza picha ya fundus', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text('JPG/PNG kutoka kamera au galeria',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkFaint)),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pick(ImageSource.camera),
                              icon: const Icon(Icons.photo_camera_outlined),
                              label: const Text('Kamera'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => _pick(ImageSource.gallery),
                              icon: const Icon(Icons.image_outlined),
                              label: const Text('Galeria'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_image != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(_image!, width: 64, height: 64, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_image!.uri.pathSegments.last,
                                  maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text('Tayari kwa uchunguzi',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkFaint)),
                            ],
                          ),
                        ),
                        TextButton(onPressed: () => setState(() => _image = null), child: const Text('Ondoa')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('Ukaguzi wa ubora', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.inkSoft)),
                  const SizedBox(height: 8),
                  const _QualityRow(title: 'Picha imechaguliwa', detail: 'Picha iko tayari kutumwa kwa uchambuzi.'),
                  const SizedBox(height: 8),
                  const _QualityRow(title: 'Muundo unaungwa mkono', detail: 'JPG/PNG kutoka kamera au galeria.'),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: widget.isAnalyzing ? null : _analyze,
                    child: widget.isAnalyzing
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                              SizedBox(width: 10),
                              Text('Inachanganua...'),
                            ],
                          )
                        : const Text('Changanua picha'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Matokeo ni msaada wa uchunguzi, si utambuzi wa mwisho.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkFaint),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  final bool ready;
  final bool checking;
  const _StatusPill({required this.ready, required this.checking});

  @override
  Widget build(BuildContext context) {
    final label = checking ? 'Inakagua...' : (ready ? 'API Tayari' : 'Offline');
    final color = checking ? AppColors.warning : (ready ? AppColors.success : AppColors.danger);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

class _QualityRow extends StatelessWidget {
  final String title;
  final String detail;
  const _QualityRow({required this.title, required this.detail});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check_circle_outline, size: 20, color: AppColors.success),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(detail, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkSoft)),
            ],
          ),
        ),
      ],
    );
  }
}
