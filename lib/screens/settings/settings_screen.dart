import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../config/env.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/generic_input.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _changingPassword = false;
  bool _showPasswordForm = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitPasswordChange() async {
    final current = _currentPasswordController.text;
    final newPass = _newPasswordController.text;
    final confirm = _confirmPasswordController.text;

    if (newPass.length < 6) {
      _showSnack('Nova senha deve ter pelo menos 6 caracteres');
      return;
    }
    if (newPass != confirm) {
      _showSnack('Confirmação de senha não confere');
      return;
    }

    setState(() => _changingPassword = true);
    final ok = await context.read<AuthProvider>().changePassword(
          currentPassword: current,
          newPassword: newPass,
        );
    if (!mounted) return;
    setState(() => _changingPassword = false);

    if (ok) {
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      setState(() => _showPasswordForm = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sair da conta'),
        content: const Text('Deseja realmente sair?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Sair',
              style: TextStyle(color: AppTheme.danger),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    await context.read<AuthProvider>().logout();
    if (mounted) context.go('/auth/login');
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifications = context.watch<NotificationProvider>();

    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        title: const Text('Configurações'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppTheme.gradientHeader),
        ),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(28)),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _SectionHeader(title: 'Conta', icon: Icons.person_outline),
            _SettingsCard(
              children: [
                ListTile(
                  leading: _IconBadge(icon: Icons.lock_outline),
                  title: const Text('Alterar senha'),
                  subtitle: const Text('Atualize sua senha de acesso'),
                  trailing: Icon(
                    _showPasswordForm
                        ? Icons.expand_less
                        : Icons.expand_more,
                    color: AppTheme.primary,
                  ),
                  onTap: () =>
                      setState(() => _showPasswordForm = !_showPasswordForm),
                ),
                if (_showPasswordForm) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      children: [
                        GenericInput(
                          label: 'Senha atual',
                          controller: _currentPasswordController,
                          obscureText: true,
                          placeholder: 'Digite a senha atual',
                        ),
                        GenericInput(
                          label: 'Nova senha',
                          controller: _newPasswordController,
                          obscureText: true,
                          placeholder: 'Mínimo 6 caracteres',
                        ),
                        GenericInput(
                          label: 'Confirmar nova senha',
                          controller: _confirmPasswordController,
                          obscureText: true,
                          placeholder: 'Repita a nova senha',
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed:
                                _changingPassword ? null : _submitPasswordChange,
                            child: _changingPassword
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Salvar nova senha'),
                          ),
                        ),
                        if (Env.skipAuth)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'Modo dev: alteração simulada localmente.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textMuted.withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: _IconBadge(
                    icon: Icons.logout,
                    color: AppTheme.danger,
                    bg: AppTheme.danger.withValues(alpha: 0.1),
                  ),
                  title: const Text(
                    'Sair',
                    style: TextStyle(color: AppTheme.danger),
                  ),
                  subtitle: const Text('Encerrar sessão no app'),
                  onTap: _logout,
                ),
              ],
            ),
            const SizedBox(height: 24),
            _SectionHeader(
              title: 'Notificações',
              icon: Icons.notifications_outlined,
            ),
            _SettingsCard(
              children: [
                SwitchListTile(
                  secondary: _IconBadge(icon: Icons.notifications_active_outlined),
                  title: const Text('Lembretes de formulários'),
                  subtitle: const Text(
                    'Avisar formulários não respondidos e repetir a cada 24h',
                  ),
                  value: notifications.enabled,
                  activeTrackColor: AppTheme.primaryLight,
                  activeThumbColor: AppTheme.primary,
                  onChanged: (v) => notifications.setEnabled(v),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primarySoft),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(children: children),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    this.color = AppTheme.primary,
    this.bg = AppTheme.primarySoft,
  });

  final IconData icon;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
