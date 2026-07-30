import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PvaiCard extends StatelessWidget {
  const PvaiCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: borderColor ?? AppTheme.border),
      ),
      child: child,
    );

    if (onTap == null) return card;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: card,
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTheme.labelStyle(color: color),
    );
  }
}

/// Barra segmentada 0–10 do mockup (dor).
class SegmentedMeter extends StatelessWidget {
  const SegmentedMeter({
    super.key,
    required this.value,
    this.max = 10,
    this.activeColor = AppTheme.intensePain,
    this.height = 10,
    this.onChanged,
  });

  final double value;
  final int max;
  final Color activeColor;
  final double height;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final filled = value.round().clamp(0, max);

    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: onChanged == null
              ? null
              : (details) {
                  final ratio = (details.localPosition.dx / constraints.maxWidth)
                      .clamp(0.0, 1.0);
                  onChanged!((ratio * max).roundToDouble());
                },
          onHorizontalDragUpdate: onChanged == null
              ? null
              : (details) {
                  final ratio = (details.localPosition.dx / constraints.maxWidth)
                      .clamp(0.0, 1.0);
                  onChanged!((ratio * max).roundToDouble());
                },
          child: Row(
            children: List.generate(max, (i) {
              final active = i < filled;
              return Expanded(
                child: Container(
                  height: height,
                  margin: EdgeInsets.only(right: i == max - 1 ? 0 : 3),
                  decoration: BoxDecoration(
                    color: active ? activeColor : AppTheme.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: AppTheme.neutral),
            const SizedBox(height: 16),
            Text(
              title,
              style: AppTheme.titleStyle(size: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: AppTheme.bodyStyle(color: AppTheme.neutral, size: 14),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.color = AppTheme.brand,
    this.outlined = false,
  });

  final String label;
  final Color color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: outlined ? 0.9 : 0.0)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
