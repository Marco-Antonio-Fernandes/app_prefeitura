import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../theme/app_theme.dart';

class HeaderMenu extends StatelessWidget {
  const HeaderMenu({super.key});

  Future<void> _openMenu(BuildContext context) async {
    final box = context.findRenderObject()! as RenderBox;
    final offset = box.localToGlobal(Offset.zero);
    final size = box.size;
    const menuWidth = 190.0;

    final action = await showMenu<String>(
      context: context,
      elevation: 12,
      color: AppTheme.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.primarySoft),
      ),
      position: RelativeRect.fromLTRB(
        offset.dx + size.width - menuWidth,
        offset.dy + size.height + 6,
        offset.dx + size.width,
        offset.dy,
      ),
      items: [
        _menuEntry('profile', Icons.person_outline, 'Meu Perfil'),
        _menuEntry('settings', Icons.settings_outlined, 'Configurações'),
        _menuEntry('logout', Icons.logout, 'Sair', color: AppTheme.danger),
      ],
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case 'profile':
        context.push('/home/profile');
      case 'settings':
        context.push('/home/settings');
      case 'logout':
        await context.read<AuthProvider>().logout();
        if (context.mounted) context.go('/auth/login');
    }
  }

  PopupMenuItem<String> _menuEntry(
    String value,
    IconData icon,
    String label, {
    Color? color,
  }) {
    final itemColor = color ?? AppTheme.textPrimary;
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 18, color: itemColor),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: itemColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surfaceCard.withValues(alpha: 0.95),
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      child: InkWell(
        onTap: () => _openMenu(context),
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(Icons.menu, size: 18, color: AppTheme.primary),
        ),
      ),
    );
  }
}

class CustomHeader extends StatelessWidget {
  const CustomHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final initial = (user?.name.isNotEmpty == true)
        ? user!.name[0].toUpperCase()
        : 'R';

    final unread = context.watch<NotificationProvider>().unreadCount;

    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.gradientHeader,
        boxShadow: [
          BoxShadow(
            color: Color(0x330D47A1),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.5),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryDark.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Olá,',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    user?.name ?? 'Visitante',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Material(
                  color: AppTheme.surfaceCard.withValues(alpha: 0.95),
                  shape: const CircleBorder(),
                  elevation: 2,
                  shadowColor: Colors.black.withValues(alpha: 0.35),
                  child: InkWell(
                    onTap: () => context.push('/home/notifications'),
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.notifications_outlined,
                        size: 20,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ),
                if (unread > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      decoration: const BoxDecoration(
                        color: AppTheme.danger,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        unread > 9 ? '9+' : '$unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            const HeaderMenu(),
          ],
        ),
      ),
    );
  }
}
