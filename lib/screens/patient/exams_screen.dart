import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_theme.dart';
import '../../widgets/pvai_ui.dart';

class ExamsScreen extends StatelessWidget {
  const ExamsScreen({super.key});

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
            Text('Exames solicitados', style: AppTheme.titleStyle(size: 22)),
            Text(
              'Para o retorno · 5 ago',
              style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 13),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz),
            color: AppTheme.surface,
            onSelected: (_) {},
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'share', child: Text('Compartilhar')),
              PopupMenuItem(value: 'help', child: Text('Ajuda')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          PvaiCard(
            color: AppTheme.brand.withValues(alpha: 0.14),
            borderColor: AppTheme.brand.withValues(alpha: 0.35),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Entregar até',
                  style: AppTheme.labelStyle(color: AppTheme.brand),
                ),
                const SizedBox(height: 6),
                Text(
                  'Retorno · 5 ago 14:30',
                  style: AppTheme.titleStyle(size: 18, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const _ExamCard(
            title: 'Raio-X lombar',
            subtitle: 'Solicitado por Dr. Alceu · 15 jul',
            status: 'Enviado',
            statusColor: AppTheme.stable,
            icon: Icons.description_outlined,
          ),
          const SizedBox(height: 12),
          PvaiCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppTheme.brand.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.science_outlined,
                        color: AppTheme.brand,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hemograma completo',
                            style: AppTheme.titleStyle(size: 17),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Solicitado por Dr. Alceu · 15 jul',
                            style: AppTheme.bodyStyle(
                              color: AppTheme.neutral,
                              size: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const StatusChip(
                      label: 'Pendente',
                      color: AppTheme.attention,
                      outlined: true,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomPaint(
                  painter: _DashedBorderPainter(
                    color: AppTheme.brand.withValues(alpha: 0.55),
                    radius: AppTheme.fieldRadius,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        Text(
                          '+ Anexar hemograma',
                          style: AppTheme.bodyStyle(color: AppTheme.brand)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Foto, PDF ou arquivo · envio seguro (TLS)',
                          style: AppTheme.bodyStyle(
                            color: AppTheme.neutral,
                            size: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Layout de demo — envio real vem depois.'),
                  ),
                );
              },
              child: const Text('Enviar ao Dr. Alceu'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.statusColor,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String status;
  final Color statusColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return PvaiCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.brand.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.brand),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.titleStyle(size: 17)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 13),
                ),
              ],
            ),
          ),
          StatusChip(label: status, color: statusColor, outlined: true),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}

class ExamsEmptyPreview extends StatelessWidget {
  const ExamsEmptyPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Exames', style: AppTheme.titleStyle(size: 22)),
      ),
      body: EmptyStateView(
        icon: Icons.folder_open_outlined,
        title: 'Nenhum exame por aqui',
        message:
            'Quando o médico solicitar um exame, ele aparece aqui para você enviar.',
        actionLabel: 'Ver atendimentos',
        onAction: () => context.go('/appointments'),
      ),
    );
  }
}
