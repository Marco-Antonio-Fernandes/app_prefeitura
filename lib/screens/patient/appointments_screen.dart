import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_theme.dart';
import '../../widgets/pvai_ui.dart';
import 'patient_shell.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: const PvaiAppBar(
        title: 'Atendimentos',
        subtitle: 'Histórico e próximos',
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          PvaiCard(
            onTap: () => context.push('/appointment-detail'),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '15 jul · Dr. Alceu Ribeiro',
                        style: AppTheme.titleStyle(size: 17),
                      ),
                    ),
                    const StatusChip(label: 'Concluído'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Dor lombar · 1ª consulta · presencial',
                  style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 14),
                ),
                const SizedBox(height: 10),
                Text(
                  '2 medicamentos · 2 exames',
                  style: AppTheme.bodyStyle(color: AppTheme.brand, size: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PvaiCard(
            onTap: () => context.push('/appointment-detail'),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '5 ago · Dr. Alceu Ribeiro',
                        style: AppTheme.titleStyle(size: 17),
                      ),
                    ),
                    const StatusChip(label: 'Agendado'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Retorno · 14:30 · remoto',
                  style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AppointmentDetailScreen extends StatelessWidget {
  const AppointmentDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Atendimento', style: AppTheme.titleStyle(size: 20)),
            Text(
              '15 jul · Dr. Alceu Ribeiro',
              style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 13),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz),
            color: AppTheme.surface,
            onSelected: (value) {
              switch (value) {
                case 'prescribe':
                  context.push('/doctor/prescribe');
                case 'exams':
                  context.push('/doctor/request-exams');
                case 'return':
                  context.push('/doctor/schedule-return');
                case 'cancel':
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppTheme.surface,
                      title: const Text('Cancelar atendimento?'),
                      content: const Text(
                        'Esta ação não pode ser desfeita (demo).',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Voltar'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.danger,
                          ),
                          child: const Text('Cancelar'),
                        ),
                      ],
                    ),
                  );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'details',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.visibility_outlined),
                  title: Text('Ver detalhes'),
                ),
              ),
              PopupMenuItem(
                value: 'prescribe',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Editar prescrição'),
                ),
              ),
              PopupMenuItem(
                value: 'pdf',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.download_outlined),
                  title: Text('Baixar receita (PDF)'),
                ),
              ),
              PopupMenuItem(
                value: 'share',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.share_outlined),
                  title: Text('Compartilhar'),
                ),
              ),
              PopupMenuDivider(),
              PopupMenuItem(
                value: 'cancel',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.delete_outline, color: AppTheme.danger),
                  title: Text(
                    'Cancelar atendimento',
                    style: TextStyle(color: AppTheme.danger),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: StatusChip(label: 'Concluído · acesso restrito'),
          ),
          const SizedBox(height: 22),
          const SectionLabel('Descrição para você'),
          const SizedBox(height: 10),
          Text(
            'Dor lombar mecânica associada a sobrecarga. Iniciamos '
            'anti-inflamatório e relaxante muscular por 7 dias, com '
            'alongamentos diários. Retorno em 3 semanas; procure a UBS '
            'se a dor irradiar para a perna.',
            style: AppTheme.bodyStyle(size: 15),
          ),
          const SizedBox(height: 28),
          const SectionLabel('Medicamentos prescritos (2)'),
          const SizedBox(height: 12),
          const _MedCard(
            name: 'Ibuprofeno',
            meta: '600 mg · comprimido',
            days: '7 dias',
            quantity: '1 comprimido',
            frequency: '8 em 8 h',
            usage: 'Via oral, após as refeições',
          ),
          const SizedBox(height: 12),
          const _MedCard(
            name: 'Ciclobenzaprina',
            meta: '5 mg · comprimido',
            days: '5 dias',
            quantity: '1 comprimido',
            frequency: '1x ao dia',
            usage: 'À noite, antes de dormir',
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/prescriptions'),
              icon: const Icon(Icons.medication_outlined),
              label: const Text('Ver prescrições e lembretes'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/doctor/prescribe'),
              icon: const Icon(Icons.medical_services_outlined),
              label: const Text('Demo médico · prescrever'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/doctor/request-exams'),
              icon: const Icon(Icons.biotech_outlined),
              label: const Text('Demo médico · solicitar exames'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/doctor/schedule-return'),
              icon: const Icon(Icons.event_outlined),
              label: const Text('Demo médico · agendar retorno'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MedCard extends StatelessWidget {
  const _MedCard({
    required this.name,
    required this.meta,
    required this.days,
    required this.quantity,
    required this.frequency,
    required this.usage,
  });

  final String name;
  final String meta;
  final String days;
  final String quantity;
  final String frequency;
  final String usage;

  @override
  Widget build(BuildContext context) {
    return PvaiCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTheme.titleStyle(size: 17)),
                    const SizedBox(height: 2),
                    Text(meta, style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 13)),
                  ],
                ),
              ),
              StatusChip(label: days, color: AppTheme.neutral),
            ],
          ),
          const SizedBox(height: 14),
          _row('Quantidade', quantity),
          _row('Frequência', frequency),
          _row('Modo de uso', usage),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label.toUpperCase(),
              style: AppTheme.labelStyle(),
            ),
          ),
          Expanded(child: Text(value, style: AppTheme.bodyStyle(size: 14))),
        ],
      ),
    );
  }
}
