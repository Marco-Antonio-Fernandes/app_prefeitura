import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/pvai_ui.dart';

class PrescriptionsScreen extends StatelessWidget {
  const PrescriptionsScreen({super.key});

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
            Text('Minhas prescrições', style: AppTheme.titleStyle(size: 22)),
            Text(
              'Ativas · lembretes ligados',
              style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 13),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.brand.withValues(alpha: 0.25),
              child: const Text(
                'M',
                style: TextStyle(
                  color: AppTheme.brand,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          PvaiCard(
            color: const Color(0xFF1A160E),
            borderColor: AppTheme.attention.withValues(alpha: 0.55),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Próxima dose',
                  style: AppTheme.labelStyle(color: AppTheme.attention),
                ),
                const SizedBox(height: 6),
                Text(
                  '16:00 · Ibuprofeno',
                  style: AppTheme.titleStyle(
                    size: 20,
                    color: AppTheme.attention,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const _RxCard(
            title: 'Ibuprofeno 600 mg',
            times: '08:00 · 16:00 · 00:00',
            day: 'Dia 3/7',
            quantity: '1 comprimido',
            remaining: '13 comp.',
            usage: 'Via oral, após as refeições',
          ),
          const SizedBox(height: 12),
          const _RxCard(
            title: 'Ciclobenzaprina 5 mg',
            times: '22:00',
            day: 'Dia 3/5',
            quantity: '1 comprimido',
            remaining: '2 comp.',
            usage: 'À noite, antes de dormir',
          ),
        ],
      ),
    );
  }
}

class _RxCard extends StatelessWidget {
  const _RxCard({
    required this.title,
    required this.times,
    required this.day,
    required this.quantity,
    required this.remaining,
    required this.usage,
  });

  final String title;
  final String times;
  final String day;
  final String quantity;
  final String remaining;
  final String usage;

  @override
  Widget build(BuildContext context) {
    return PvaiCard(
      padding: const EdgeInsets.all(16),
      onTap: () => _openActions(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTheme.titleStyle(size: 17))),
              StatusChip(label: day, color: AppTheme.stable, outlined: true),
            ],
          ),
          const SizedBox(height: 8),
          Text(times, style: AppTheme.dataStyle(color: AppTheme.ink, size: 15)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _kv('Quantidade', quantity)),
              Expanded(child: _kv('Restam', remaining)),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),
          _kv('Modo de uso', usage),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(k.toUpperCase(), style: AppTheme.labelStyle()),
        const SizedBox(height: 4),
        Text(v, style: AppTheme.bodyStyle(size: 14)),
      ],
    );
  }

  Future<void> _openActions(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(title, style: AppTheme.titleStyle(size: 18)),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.schedule, color: AppTheme.ink),
                title: const Text('Ajustar horários dos lembretes'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.check_circle_outline, color: AppTheme.ink),
                title: const Text('Marcar dose como tomada'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.visibility_outlined, color: AppTheme.ink),
                title: const Text('Ver bula / detalhes'),
                onTap: () => Navigator.pop(context),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.cancel_outlined, color: AppTheme.danger),
                title: const Text(
                  'Pausar lembretes',
                  style: TextStyle(color: AppTheme.danger),
                ),
                onTap: () => Navigator.pop(context),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
