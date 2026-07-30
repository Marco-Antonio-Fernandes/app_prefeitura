import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/alert_provider.dart';
import '../theme/app_theme.dart';

class AlertOverlay extends StatelessWidget {
  const AlertOverlay({super.key, required this.child});

  final Widget child;

  Color _color(AlertType type) {
    switch (type) {
      case AlertType.success:
        return AppTheme.success;
      case AlertType.error:
        return AppTheme.danger;
      case AlertType.warning:
        return const Color(0xFFFB8C00);
      case AlertType.info:
        return AppTheme.primary;
    }
  }

  IconData _icon(AlertType type) {
    switch (type) {
      case AlertType.success:
        return Icons.check_circle_outline;
      case AlertType.error:
        return Icons.error_outline;
      case AlertType.warning:
        return Icons.warning_amber_outlined;
      case AlertType.info:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Consumer<AlertProvider>(
          builder: (context, alertProvider, _) {
            if (!alertProvider.visible || alertProvider.alert == null) {
              return const SizedBox.shrink();
            }

            final alert = alertProvider.alert!;
            final color = _color(alert.type);
            return Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 20,
              right: 20,
              child: Material(
                elevation: 6,
                shadowColor: color.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: color.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(_icon(alert.type), color: color, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          alert.message,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
