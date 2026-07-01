import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/api_errors.dart';
import '../../utils/cpf_utils.dart';
import '../../widgets/generic_input.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _cpfController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String? _nameError;
  String? _emailError;
  String? _cpfError;
  String? _passwordError;
  String? _confirmError;
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _cpfController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool _validate() {
    var valid = true;
    setState(() {
      _nameError = null;
      _emailError = null;
      _cpfError = null;
      _passwordError = null;
      _confirmError = null;

      if (_nameController.text.trim().length < 3) {
        _nameError = 'Informe seu nome completo';
        valid = false;
      }

      final email = _emailController.text.trim();
      if (email.isEmpty || !email.contains('@')) {
        _emailError = 'Email inválido';
        valid = false;
      }

      if (!CpfUtils.isValid(_cpfController.text)) {
        _cpfError = 'CPF inválido';
        valid = false;
      }

      if (_passwordController.text.length < 6) {
        _passwordError = 'Senha deve ter pelo menos 6 caracteres';
        valid = false;
      }

      if (_passwordController.text != _confirmController.text) {
        _confirmError = 'As senhas não conferem';
        valid = false;
      }
    });
    return valid;
  }

  Future<void> _submit() async {
    if (!_validate()) return;

    setState(() => _loading = true);
    final cpf = CpfUtils.clean(_cpfController.text);
    final password = _passwordController.text;

    final result = await context.read<AuthProvider>().register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          cpf: cpf,
          password: password,
        );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result == RegisterResult.success) {
      context.go(
        '/auth/pending-validation?cpf=${Uri.encodeComponent(cpf)}',
        extra: {'password': password},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.gradientBackground),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/app_icon.png',
                        height: 100,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.favorite_outline,
                          size: 64,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Criar conta',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Após o cadastro, aguarde a validação da prefeitura',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 28),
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
                            label: 'Nome completo',
                            controller: _nameController,
                            placeholder: 'Seu nome',
                            error: _nameError,
                            isRequired: true,
                          ),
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
                            isRequired: true,
                          ),
                          GenericInput(
                            label: 'Email',
                            controller: _emailController,
                            placeholder: 'seu@email.com',
                            keyboardType: TextInputType.emailAddress,
                            error: _emailError,
                            isRequired: true,
                          ),
                          GenericInput(
                            label: 'Senha',
                            controller: _passwordController,
                            obscureText: true,
                            placeholder: 'Mínimo 6 caracteres',
                            error: _passwordError,
                            isRequired: true,
                          ),
                          GenericInput(
                            label: 'Confirmar senha',
                            controller: _confirmController,
                            obscureText: true,
                            placeholder: 'Repita a senha',
                            error: _confirmError,
                            isRequired: true,
                          ),
                          const SizedBox(height: 8),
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
                                  : const Text('Cadastrar'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => context.go('/auth/login'),
                      child: const Text('Já tenho conta — Entrar'),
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
