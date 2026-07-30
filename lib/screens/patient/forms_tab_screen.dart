import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/form.dart';
import '../../providers/notification_provider.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pvai_ui.dart';
import 'patient_shell.dart';

class FormsTabScreen extends StatefulWidget {
  const FormsTabScreen({super.key});

  @override
  State<FormsTabScreen> createState() => _FormsTabScreenState();
}

class _FormsTabScreenState extends State<FormsTabScreen> {
  final _api = ApiService();
  final _storage = StorageService();
  List<FormSummary> _forms = [];
  final Map<String, bool> _answered = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final forms = await _api.fetchUserForms();
      final status = <String, bool>{};
      for (final form in forms) {
        status[form.idForm] = await _storage.isFormAnswered(form.idForm);
      }
      if (!mounted) return;
      setState(() {
        _forms = forms;
        _answered
          ..clear()
          ..addAll(status);
      });
      await context.read<NotificationProvider>().syncAssignedForms(forms);
    } catch (_) {
      if (mounted) setState(() => _forms = []);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: const PvaiAppBar(title: 'Formulários'),
      body: RefreshIndicator(
        onRefresh: _fetch,
        child: _loading
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: CircularProgressIndicator()),
                ],
              )
            : _forms.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 48),
                      EmptyStateView(
                        icon: Icons.assignment_outlined,
                        title: 'Nenhum formulário por aqui',
                        message:
                            'Quando a prefeitura atribuir uma avaliação, ela aparece nesta lista.',
                        actionLabel: 'Ver demo · dor',
                        onAction: () => context.push('/pain-assessment'),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    itemCount: _forms.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == _forms.length) {
                        return OutlinedButton.icon(
                          onPressed: () => context.push('/pain-assessment'),
                          icon: const Icon(Icons.touch_app_outlined),
                          label: const Text('Abrir layout de avaliação de dor'),
                        );
                      }
                      final form = _forms[index];
                      final answered = _answered[form.idForm] ?? false;
                      return PvaiCard(
                        onTap: answered
                            ? null
                            : () async {
                                final ok = await context.push<bool>(
                                  '/forms/${form.idForm}',
                                );
                                if (mounted && ok == true) await _fetch();
                              },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    form.title,
                                    style: AppTheme.titleStyle(size: 17),
                                  ),
                                ),
                                StatusChip(
                                  label: answered ? 'Respondido' : 'Pendente',
                                  color: answered
                                      ? AppTheme.stable
                                      : AppTheme.attention,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              dateFormat.format(
                                DateTime.tryParse(form.updatedAt) ??
                                    DateTime.now(),
                              ),
                              style: AppTheme.labelStyle(),
                            ),
                            if (form.description != null) ...[
                              const SizedBox(height: 10),
                              Text(
                                form.description!,
                                style: AppTheme.bodyStyle(
                                  color: AppTheme.neutral,
                                  size: 14,
                                ),
                              ),
                            ],
                            if (!answered) ...[
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: () async {
                                    final ok = await context.push<bool>(
                                      '/forms/${form.idForm}',
                                    );
                                    if (mounted && ok == true) await _fetch();
                                  },
                                  child: const Text('Responder agora'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
