import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/form.dart';
import '../../providers/notification_provider.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_header.dart';

class QuickAccessItem {
  const QuickAccessItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

const _quickAccessItems = [
  QuickAccessItem(icon: Icons.campaign_outlined, label: 'Queixas'),
  QuickAccessItem(icon: Icons.calendar_month_outlined, label: 'Agendar'),
  QuickAccessItem(icon: Icons.schedule_outlined, label: 'Retorno'),
  QuickAccessItem(icon: Icons.medication_outlined, label: 'Remédios'),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: Column(
        children: [
          const CustomHeader(),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                ),
              ),
              child: RefreshIndicator(
                color: AppTheme.primary,
                backgroundColor: AppTheme.surfaceCard,
                onRefresh: _fetchForms,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                  children: [
                    _SectionTitle(
                      title: 'Acesso Rápido',
                      icon: Icons.bolt_outlined,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: _quickAccessItems.map((item) {
                        return Column(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 62,
                                  height: 62,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppTheme.primarySoft,
                                        AppTheme.surfaceElevated,
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppTheme.primaryMuted.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Icon(
                                    item.icon,
                                    size: 26,
                                    color: AppTheme.primary,
                                  ),
                                ),
                                Positioned(
                                  top: -6,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryLight,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Em breve',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item.label,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32),
                    _SectionTitle(
                      title: 'Formulários',
                      icon: Icons.assignment_outlined,
                    ),
                    const SizedBox(height: 14),
                    if (_loadingForms)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: CircularProgressIndicator(color: AppTheme.primary),
                        ),
                      )
                    else if (_forms.isEmpty)
                      _EmptyState()
                    else
                      ..._forms.map((form) {
                        final alreadyAnswered = _answered[form.idForm] ?? false;
                        return _FormCard(
                          form: form,
                          dateFormat: dateFormat,
                          alreadyAnswered: alreadyAnswered,
                          onStart: () async {
                            final submitted = await context.push<bool>(
                              '/home/forms/${form.idForm}',
                            );
                            if (mounted && submitted == true) {
                              await _loadAnsweredStatus(_forms);
                            }
                          },
                        );
                      }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primarySoft),
      ),
      child: const Column(
        children: [
          Icon(Icons.inbox_outlined, size: 40, color: AppTheme.primaryMuted),
          SizedBox(height: 12),
          Text(
            'Nenhum formulário encontrado.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({
    required this.form,
    required this.dateFormat,
    required this.alreadyAnswered,
    required this.onStart,
  });

  final FormSummary form;
  final DateFormat dateFormat;
  final bool alreadyAnswered;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primarySoft.withValues(alpha: 0.7)),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: AppTheme.primary,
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
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateFormat.format(
                          DateTime.tryParse(form.updatedAt) ?? DateTime.now(),
                        ),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (form.description != null) ...[
              const SizedBox(height: 12),
              Text(
                form.description!,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  height: 1.4,
                  fontSize: 14,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: alreadyAnswered ? null : onStart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: alreadyAnswered
                      ? AppTheme.textMuted
                      : AppTheme.primary,
                  disabledBackgroundColor: AppTheme.textMuted.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  alreadyAnswered ? 'Respondido' : 'Iniciar',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
