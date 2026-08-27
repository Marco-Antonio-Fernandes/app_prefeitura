import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Logo oficial — faixa roxa + “Paranavaí Sem Dor” (só imagem, sem texto duplicado).
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.width = 260,
  });

  final double width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo_paranavai.png',
      width: width,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) {
        return Image.asset(
          'assets/images/app_icon.png',
          width: width,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => Icon(
            Icons.health_and_safety_outlined,
            size: width * 0.35,
            color: AppTheme.brand,
          ),
        );
      },
    );
  }
}

class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({
    super.key,
    this.logoWidth = 260,
    this.title,
    this.subtitle,
    this.showTitle = true,
    this.onDarkBackground = false,
  });

  final double logoWidth;
  final String? title;
  final String? subtitle;
  final bool showTitle;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        onDarkBackground ? Colors.white : AppTheme.textPrimary;
    final subtitleColor = onDarkBackground
        ? Colors.white.withValues(alpha: 0.72)
        : AppTheme.textSecondary;

    return Column(
      children: [
        AppLogo(width: logoWidth),
        if (showTitle && title != null) ...[
          const SizedBox(height: 16),
          Text(
            title!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: titleColor,
              letterSpacing: -0.5,
              height: 1.1,
            ),
          ),
        ],
        if (subtitle != null) ...[
          SizedBox(height: showTitle && title != null ? 8 : 12),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: subtitleColor,
              fontSize: 15,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }
}
