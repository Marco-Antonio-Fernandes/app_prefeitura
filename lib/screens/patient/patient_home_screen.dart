import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/form.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pvai_ui.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  final _api = ApiService();
  final _storage = StorageService();

  List<FormSummary> _forms = [];
  final Map<String, bool> _answered = {};
  bool _loadingForms = true;

  @override
  void initState() {
    super.initState();
    _fetchForms();
  }

  Future<void> _loadAnsweredStatus(List<FormSummary> forms) async {
    final status = <String, bool>{};
    for (final form in forms) {
      status[form.idForm] = await _storage.isFormAnswered(form.idForm);
    }
    if (mounted) {
      setState(() {
        _answered
          ..clear()
          ..addAll(status);
      });
    }
  }

  Future<void> _fetchForms() async {
    setState(() => _loadingForms = true);
    try {
      final forms = await _api.fetchUserForms();
      setState(() => _forms = forms);
      await _loadAnsweredStatus(forms);
      if (mounted) {
        await context.read<NotificationProvider>().syncAssignedForms(forms);
      }
    } catch (_) {
      setState(() => _forms = []);
    } finally {
      if (mounted) setState(() => _loadingForms = false);
    }
  }

  FormSummary? get _pendingForm {
    for (final form in _forms) {
      if (!(_answered[form.idForm] ?? false)) return form;
    }
    return null;
  }

  String _firstName(String? full) {
    if (full == null || full.trim().isEmpty) return 'Marina';
    return full.trim().split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final first = _firstName(user?.name);
    final initial = first.isNotEmpty ? first[0].toUpperCase() : 'M';
    final pending = _pendingForm;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.brand,
          backgroundColor: AppTheme.surface,
          onRefresh: _fetchForms,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Olá, $first', style: AppTheme.displayStyle(size: 32)),
                        const SizedBox(height: 6),
                        Text(
                          'UBS Jardim Ouro Branco',
                          style: AppTheme.bodyStyle(
                            color: AppTheme.neutral,
                            size: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppTheme.surfaceElevated,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              PvaiCard(
                color: AppTheme.brand,
                borderColor: AppTheme.brand,
                padding: const EdgeInsets.all(18),
                onTap: () => context.push('/appointment-detail'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel(
                      'Próximo atendimento',
                      color: Colors.white70,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Dr. Alceu Ribeiro · Ortopedia',
                      style: AppTheme.titleStyle(size: 18, color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Ter, 15 jul · 14:30 · presencial',
                      style: AppTheme.bodyStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        size: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (_loadingForms)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                PvaiCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionLabel('Formulário pendente'),
                      const SizedBox(height: 10),
                      Text(
                        pending?.title ?? 'Avaliação de dor — semanal',
                        style: AppTheme.titleStyle(size: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pending?.description?.isNotEmpty == true
                            ? pending!.description!
                            : 'Leva ~3 min. Ajuda o médico a acompanhar sua evolução.',
                        style: AppTheme.bodyStyle(
                          color: AppTheme.neutral,
                          size: 14,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () async {
                            if (pending != null) {
                              final submitted = await context.push<bool>(
                                '/forms/${pending.idForm}',
                              );
                              if (mounted && submitted == true) {
                                await _loadAnsweredStatus(_forms);
                              }
                            } else {
                              context.push('/pain-assessment');
                            }
                          },
                          child: const Text('Responder agora'),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 22),
              Text('Nível de dor hoje', style: AppTheme.titleStyle(size: 18)),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('6', style: AppTheme.displayStyle(size: 36)),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6, left: 4),
                    child: Text(
                      '/ 10',
                      style: AppTheme.bodyStyle(color: AppTheme.neutral),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const SegmentedMeter(value: 6),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _MiniLink(
                      label: 'Prescrições',
                      icon: Icons.medication_outlined,
                      onTap: () => context.push('/prescriptions'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniLink(
                      label: 'Exames',
                      icon: Icons.biotech_outlined,
                      onTap: () => context.push('/exams'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniLink(
                      label: 'Médico',
                      icon: Icons.medical_services_outlined,
                      onTap: () => context.push('/doctor/prescribe'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniLink extends StatelessWidget {
  const _MiniLink({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PvaiCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.brand, size: 22),
          const SizedBox(height: 6),
          Text(
            label,
            style: AppTheme.bodyStyle(size: 12, color: AppTheme.neutral),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
