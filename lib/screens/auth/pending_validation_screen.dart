import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/api_errors.dart';
import '../../utils/cpf_utils.dart';

class PendingValidationScreen extends StatefulWidget {
  const PendingValidationScreen({
    super.key,
    required this.cpf,
    this.password,
  });

  final String cpf;
  final String? password;

  @override
  State<PendingValidationScreen> createState() =>
      _PendingValidationScreenState();
}

class _PendingValidationScreenState extends State<PendingValidationScreen> {
  Timer? _pollTimer;
  bool _checking = false;
  bool _approved = false;

  String get _formattedCpf => CpfUtils.format(widget.cpf);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startMonitoring());
  }

  Future<void> _startMonitoring() async {
    if (!mounted) return;
    await context.read<NotificationProvider>().scheduleBackgroundMonitoring();

    if (widget.password != null) {
      _pollTimer = Timer.periodic(
        const Duration(seconds: 30),
        (_) => _checkStatus(silent: true),
      );
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) _checkStatus(silent: true);
      });
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkStatus({bool silent = false}) async {
    if (_checking || _approved) return;

    if (widget.password == null) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Use o login com CPF para verificar se já foi aprovado.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    setState(() => _checking = true);

    final result = await context.read<AuthProvider>().login(
          widget.cpf,
          widget.password!,
          silent: true,
        );

    if (!mounted) return;
    setState(() => _checking = false);

    if (result == LoginResult.success && !_approved) {
      _approved = true;
      _pollTimer?.cancel();
      await StorageService().clearPendingValidationCpf();
      if (!mounted) return;
      await context.read<NotificationProvider>().notifyAccountApproved();
      if (!mounted) return;
      context.go('/home');
    } else if (!silent && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Conta ainda aguardando validação...'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppTheme.logoBackground,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => context.go(
                      '/auth/login?cpf=${Uri.encodeComponent(widget.cpf)}',
                    ),
                    icon: const Icon(Icons.arrow_back),
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: AppTheme.formCardDecoration,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: AppTheme.surfaceElevated,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.hourglass_top,
                          size: 48,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Aguardando validação',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Cadastro recebido para o CPF:\n$_formattedCpf',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'A prefeitura precisa aprovar seu cadastro antes do primeiro acesso. '
                        'Você receberá uma notificação no celular em até 1 minuto quando liberado — '
                        'mesmo com o app fechado.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          height: 1.45,
                        ),
                      ),
                      if (_checking) ...[
                        const SizedBox(height: 20),
                        const CircularProgressIndicator(color: AppTheme.primary),
                      ],
                    ],
                  ),
                ),
                const Spacer(),
                if (widget.password != null)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _checking ? null : () => _checkStatus(),
                      child: const Text('Verificar agora'),
                    ),
                  ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.go(
                      '/auth/login?cpf=${Uri.encodeComponent(widget.cpf)}',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(color: AppTheme.primary),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Ir para login'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
