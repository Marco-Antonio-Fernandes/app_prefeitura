import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/answered_form.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/api_errors.dart';
import '../../utils/cpf_utils.dart';
import '../../widgets/generic_input.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _storage = StorageService();
  List<AnsweredFormRecord> _answeredForms = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAnsweredForms();
  }

  Future<void> _loadAnsweredForms() async {
    final forms = await _storage.getAnsweredForms();
    if (mounted) {
      setState(() {
        _answeredForms = forms;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final initial = (user?.name.isNotEmpty == true)
        ? user!.name[0].toUpperCase()
        : '?';
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        title: const Text('Meu Perfil'),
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
        child: RefreshIndicator(
          color: AppTheme.primary,
          onRefresh: _loadAnsweredForms,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _UserCard(userName: user?.name ?? '', initial: initial, user: user),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 20,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Formulários respondidos (${_answeredForms.length})',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: CircularProgressIndicator(color: AppTheme.primary),
                  ),
                )
              else if (_answeredForms.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.primarySoft),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 40,
                        color: AppTheme.primaryMuted,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Nenhum formulário respondido ainda.',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                )
              else
                ..._answeredForms.map(
                  (form) => _AnsweredFormTile(
                    form: form,
                    dateFormat: dateFormat,
                  ),
                ),
              const SizedBox(height: 28),
              _PrivacyDataSection(onDataCleared: _loadAnsweredForms),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivacyDataSection extends StatelessWidget {
  const _PrivacyDataSection({required this.onDataCleared});

  final VoidCallback onDataCleared;

  void _showDataInfo(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.shield_outlined, color: AppTheme.primary),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Seus dados no app',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const _DataInfoItem(
              icon: Icons.person_outline,
              title: 'Conta',
              description:
                  'Nome, CPF, e-mail e status ficam no servidor da prefeitura.',
            ),
            const _DataInfoItem(
              icon: Icons.phone_android_outlined,
              title: 'Neste aparelho',
              description:
                  'Sessão de login, histórico local de formulários respondidos, '
                  'notificações e preferências do app.',
            ),
            const _DataInfoItem(
              icon: Icons.lock_outline,
              title: 'Segurança',
              description:
                  'Senha nunca é exibida. Credenciais pendentes de validação '
                  'ficam criptografadas só enquanto aguarda aprovação.',
            ),
            const SizedBox(height: 8),
            Text(
              'Você pode apagar os dados deste aparelho ou solicitar a exclusão '
              'completa da conta abaixo.',
              style: TextStyle(
                color: AppTheme.textSecondary.withValues(alpha: 0.95),
                height: 1.45,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClearLocalData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Limpar dados deste aparelho?'),
        content: const Text(
          'Isso apaga neste celular:\n'
          '• sessão de login\n'
          '• histórico local de formulários\n'
          '• notificações e preferências\n\n'
          'Sua conta na prefeitura continua existindo. '
          'Você precisará entrar de novo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Limpar dados'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<AuthProvider>().clearLocalData();
    if (!context.mounted) return;
    onDataCleared();
    context.go('/auth/login');
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();
    var understood = false;
    var loading = false;

    final result = await showDialog<DeleteAccountResult>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final canSubmit = understood &&
              !loading &&
              passwordController.text.length >= 6 &&
              confirmController.text == 'EXCLUIR';

          return AlertDialog(
            title: const Text('Excluir minha conta'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.danger.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.danger.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber_rounded, color: AppTheme.danger),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Ação irreversível. Remove sua conta, respostas '
                            'e dados associados no sistema da prefeitura.',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              height: 1.4,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GenericInput(
                    label: 'Confirme sua senha',
                    controller: passwordController,
                    obscureText: true,
                    placeholder: 'Digite sua senha atual',
                    isRequired: true,
                  ),
                  GenericInput(
                    label: 'Digite EXCLUIR para confirmar',
                    controller: confirmController,
                    placeholder: 'EXCLUIR',
                    isRequired: true,
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: understood,
                    activeColor: AppTheme.danger,
                    onChanged: loading
                        ? null
                        : (v) => setDialogState(() => understood = v ?? false),
                    title: const Text(
                      'Entendo que não poderei recuperar minha conta',
                      style: TextStyle(fontSize: 13),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: loading ? null : () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.danger,
                ),
                onPressed: canSubmit
                    ? () async {
                        setDialogState(() => loading = true);
                        final deleteResult = await context
                            .read<AuthProvider>()
                            .deleteAccount(passwordController.text);
                        if (ctx.mounted) Navigator.pop(ctx, deleteResult);
                      }
                    : null,
                child: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.surfaceCard,
                        ),
                      )
                    : const Text('Excluir conta'),
              ),
            ],
          );
        },
      ),
    );

    passwordController.dispose();
    confirmController.dispose();

    if (!context.mounted || result == null) return;

    switch (result) {
      case DeleteAccountResult.success:
        onDataCleared();
        context.go('/auth/login');
      case DeleteAccountResult.notAvailable:
        await _showDeletionFallback(context);
      case DeleteAccountResult.invalidPassword:
      case DeleteAccountResult.error:
        break;
    }
  }

  Future<void> _showDeletionFallback(BuildContext context) async {
    final clearLocal = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Exclusão pelo app indisponível'),
        content: const Text(
          'O servidor ainda não permite excluir a conta diretamente pelo app.\n\n'
          'Você pode:\n'
          '1. Apagar todos os dados deste aparelho agora\n'
          '2. Solicitar exclusão da conta entrando em contato com a prefeitura\n\n'
          'Deseja apagar os dados locais deste celular?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Fechar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Apagar dados locais'),
          ),
        ],
      ),
    );

    if (clearLocal == true && context.mounted) {
      await _confirmClearLocalData(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.privacy_tip_outlined, size: 20, color: AppTheme.primary),
            const SizedBox(width: 8),
            const Text(
              'Privacidade e dados',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primarySoft),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.info_outline, color: AppTheme.primary),
                ),
                title: const Text('O que guardamos'),
                subtitle: const Text('Veja onde seus dados ficam salvos'),
                trailing: const Icon(Icons.chevron_right, color: AppTheme.textMuted),
                onTap: () => _showDataInfo(context),
              ),
              const Divider(height: 1, indent: 72),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.cleaning_services_outlined,
                    color: AppTheme.primary,
                  ),
                ),
                title: const Text('Limpar dados deste aparelho'),
                subtitle: const Text(
                  'Apaga histórico, notificações e sessão neste celular',
                ),
                trailing: const Icon(Icons.chevron_right, color: AppTheme.textMuted),
                onTap: () => _confirmClearLocalData(context),
              ),
              const Divider(height: 1, indent: 72),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.delete_forever_outlined, color: AppTheme.danger),
                ),
                title: const Text(
                  'Excluir minha conta',
                  style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Remove sua conta e dados no sistema da prefeitura',
                ),
                trailing: const Icon(Icons.chevron_right, color: AppTheme.danger),
                onTap: () => _confirmDeleteAccount(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DataInfoItem extends StatelessWidget {
  const _DataInfoItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    height: 1.4,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.userName,
    required this.initial,
    required this.user,
  });

  final String userName;
  final String initial;
  final User? user;

  @override
  Widget build(BuildContext context) {
    final cpf = user?.cpf;
    final formattedCpf =
        cpf != null && cpf.isNotEmpty ? CpfUtils.format(cpf) : null;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primarySoft),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryLight, AppTheme.primary],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppTheme.surfaceCard,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            userName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user?.email ?? '',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 20),
          const Divider(color: AppTheme.primarySoft),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.email_outlined,
            label: 'Email',
            text: user?.email ?? '',
          ),
          if (formattedCpf != null)
            _InfoRow(
              icon: Icons.badge_outlined,
              label: 'CPF',
              text: formattedCpf,
            ),
          _InfoRow(
            icon: Icons.verified_outlined,
            label: 'Status',
            text: user?.active == true ? 'Conta ativa' : 'Conta inativa',
            valueColor:
                user?.active == true ? AppTheme.success : AppTheme.textMuted,
          ),
          _InfoRow(
            icon: Icons.fingerprint,
            label: 'ID',
            text: user?.idUser ?? '',
          ),
        ],
      ),
    );
  }
}

class _AnsweredFormTile extends StatelessWidget {
  const _AnsweredFormTile({
    required this.form,
    required this.dateFormat,
  });

  final AnsweredFormRecord form;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primarySoft),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.task_alt,
              color: AppTheme.success,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  form.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Respondido em ${dateFormat.format(form.answeredAt)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.text,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String text;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppTheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 15,
                    color: valueColor ?? AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
