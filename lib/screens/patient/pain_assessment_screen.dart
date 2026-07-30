import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/pvai_ui.dart';

class PainAssessmentScreen extends StatefulWidget {
  const PainAssessmentScreen({super.key});

  @override
  State<PainAssessmentScreen> createState() => _PainAssessmentScreenState();
}

class _PainAssessmentScreenState extends State<PainAssessmentScreen> {
  static const _locations = [
    'Lombar',
    'Cervical',
    'Joelho D.',
    'Ombro',
    'Quadril',
    'Cabeça',
  ];

  final Set<String> _selected = {'Lombar', 'Joelho D.'};
  double _intensity = 7;
  int _step = 4;
  static const _total = 9;

  String get _painLabel {
    if (_intensity <= 3) return 'dor leve';
    if (_intensity <= 6) return 'dor moderada';
    return 'dor forte';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Avaliação de dor', style: AppTheme.titleStyle(size: 20)),
            Text(
              'Pergunta $_step de $_total',
              style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 13),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: SegmentedMeter(
              value: _step.toDouble(),
              max: _total,
              activeColor: AppTheme.intensePain,
              height: 7,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                const SectionLabel('Localização'),
                const SizedBox(height: 8),
                Text(
                  'Onde está a sua dor agora?',
                  style: AppTheme.titleStyle(size: 22),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _locations.map((loc) {
                    final selected = _selected.contains(loc);
                    return FilterChip(
                      label: Text(loc),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (value) {
                        setState(() {
                          if (value) {
                            _selected.add(loc);
                          } else {
                            _selected.remove(loc);
                          }
                        });
                      },
                      selectedColor: AppTheme.brand,
                      backgroundColor: AppTheme.surface,
                      side: BorderSide(
                        color: selected ? AppTheme.brand : AppTheme.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
                const SectionLabel('Intensidade (0–10)'),
                const SizedBox(height: 8),
                Text(
                  'Quão forte é essa dor?',
                  style: AppTheme.titleStyle(size: 22),
                ),
                const SizedBox(height: 18),
                SegmentedMeter(
                  value: _intensity,
                  activeColor: AppTheme.intensePain,
                  height: 12,
                  onChanged: (v) => setState(() => _intensity = v),
                ),
                const SizedBox(height: 14),
                Text.rich(
                  TextSpan(
                    text: 'Selecionado ',
                    style: AppTheme.bodyStyle(color: AppTheme.neutral),
                    children: [
                      TextSpan(
                        text: '${_intensity.round()} · $_painLabel',
                        style: AppTheme.bodyStyle(
                          color: AppTheme.ink,
                          size: 15,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _step > 1
                          ? () => setState(() => _step--)
                          : () => Navigator.of(context).maybePop(),
                      child: const Text('Voltar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: FilledButton(
                      onPressed: () {
                        if (_step < _total) {
                          setState(() => _step++);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Layout de demo concluído.'),
                            ),
                          );
                          Navigator.of(context).maybePop();
                        }
                      },
                      child: Text(_step < _total ? 'Continuar' : 'Concluir'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
