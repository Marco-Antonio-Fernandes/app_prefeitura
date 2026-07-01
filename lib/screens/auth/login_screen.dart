import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/api_errors.dart';
import '../../utils/cpf_utils.dart';
import '../../widgets/generic_input.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.initialCpf,
    this.showApprovedMessage = false,
  });

  final String? initialCpf;
  final bool showApprovedMessage;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _cpfController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _cpfError;
  String? _passwordError;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialCpf != null) {
      _cpfController.text = CpfUtils.format(widget.initialCpf!);
    }
    if (widget.showApprovedMessage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Conta aprovada! Faça login para continuar.'),
              backgroundColor: AppTheme.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _cpfController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _validate() {
    var valid = true;
    setState(() {
      _cpfError = null;
      _passwordError = null;

      if (!CpfUtils.isValid(_cpfController.text)) {
        _cpfError = 'CPF inválido';
        valid = false;
      }

      if (_passwordController.text.length < 6) {
        _passwordError = 'Senha deve ter pelo menos 6 caracteres';
        valid = false;
      }
    });
    return valid;
  }

  Future<void> _submit() async {
    if (!_validate()) return;

    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final cpf = CpfUtils.clean(_cpfController.text);

    final result = await auth.login(cpf, _passwordController.text);

    if (!mounted) return;
    setState(() => _loading = false);

    switch (result) {
      case LoginResult.success:
        context.go('/home');
      case LoginResult.pendingValidation:
        context.go(
          '/auth/pending-validation?cpf=${Uri.encodeComponent(cpf)}',
          extra: {'password': _passwordController.text},
        );
      case LoginResult.invalidCredentials:
      case LoginResult.error:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.gradientBackground,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/app_icon.png',
                        height: 140,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.favorite_outline,
                          size: 80,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Paranavaí Sem Dor',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryDark,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Entre com seu CPF',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 36),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.primarySoft),
                        boxShadow: AppTheme.cardShadow,
                      ),
                      child: Column(
                        children: [
                          GenericInput(
                            label: 'CPF',
                            controller: _cpfController,
                            placeholder: '000.000.000-00',
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              CpfInputFormatter(),
                            ],
                            error: _cpfError,
                          ),
                          GenericInput(
                            label: 'Senha',
                            controller: _passwordController,
                            placeholder: 'Digite sua senha',
                            obscureText: true,
                            error: _passwordError,
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primary,
                                minimumSize: const Size.fromHeight(52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _loading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Entrar',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => context.go('/auth/register'),
                      child: const Text('Não tenho conta — Cadastrar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

