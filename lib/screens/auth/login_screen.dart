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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('PVAI Sem Dor', style: AppTheme.displayStyle(size: 32)),
                    const SizedBox(height: 6),
                    Text(
                      'Prefeitura de Paranavaí · UNIPAR',
                      style: AppTheme.labelStyle(),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: AppTheme.formCardDecoration,
                      child: Column(
                        children: [
                          GenericInput(
                            label: 'CPF ou Cartão SUS',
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
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Recuperação de senha em breve.',
                                    ),
                                  ),
                                );
                              },
                              child: const Text('Esqueci minha senha'),
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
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
                                  : const Text('Entrar'),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Expanded(child: Divider()),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: Text('ou', style: AppTheme.labelStyle()),
                              ),
                              const Expanded(child: Divider()),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Login gov.br — layout pronto, integração depois.',
                                    ),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                              ),
                              child: const Text('Entrar com gov.br'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextButton(
                      onPressed: () => context.go('/auth/register'),
                      child: Text.rich(
                        TextSpan(
                          text: 'Ainda não tem conta? ',
                          style: AppTheme.bodyStyle(color: AppTheme.neutral),
                          children: const [
                            TextSpan(
                              text: 'Cadastre-se',
                              style: TextStyle(
                                color: AppTheme.brand,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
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
