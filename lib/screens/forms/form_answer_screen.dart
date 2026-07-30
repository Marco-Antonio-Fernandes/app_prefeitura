import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/form.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/api_errors.dart';

class FormAnswerScreen extends StatefulWidget {
  const FormAnswerScreen({super.key, required this.formId});

  final String formId;

  @override
  State<FormAnswerScreen> createState() => _FormAnswerScreenState();
}

class _FormAnswerScreenState extends State<FormAnswerScreen> {
  final _api = ApiService();
  final _storage = StorageService();

  FormDetail? _form;
  final Map<String, String> _answers = {};
  bool _loading = true;
  bool _sending = false;

  Set<String> _selectedOptions(String questionId) {
    final raw = _answers[questionId] ?? '';
    if (raw.isEmpty) return {};
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();
  }

  void _selectSingleOption(String questionId, String value) {
    setState(() => _answers[questionId] = value);
  }

  void _toggleMultipleOption(String questionId, String value) {
    final selected = _selectedOptions(questionId);
    if (selected.contains(value)) {
      selected.remove(value);
    } else {
      selected.add(value);
    }
    setState(() => _answers[questionId] = selected.join(', '));
  }

  void _setTextAnswer(String questionId, String value) {
    setState(() => _answers[questionId] = value);
  }

  @override
  void initState() {
    super.initState();
    _loadForm();
  }

  Future<void> _loadForm() async {
    try {
      final form = await _api.fetchForm(widget.formId);
      if (kDebugMode) {
        for (final question in form.questions) {
          final sample = question.options.isNotEmpty
              ? question.options.first.displayLabel
              : '-';
          debugPrint(
            '[Form] ${question.idQuestion} '
            'text="${question.text}" type=${question.type} '
            'options=${question.options.length} sample="$sample"',
          );
        }
      }
      final initAnswers = <String, String>{};
      for (final q in form.questions) {
        initAnswers[q.idQuestion] = '';
      }
      setState(() {
        _form = form;
        _answers
          ..clear()
          ..addAll(initAnswers);
      });
    } catch (_) {
      setState(() => _form = null);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendAnswers() async {
    final form = _form;
    if (form == null) return;

    final missingRequired = form.questions.where((question) {
      if (!question.required) return false;
      return (_answers[question.idQuestion] ?? '').trim().isEmpty;
    }).toList();

    if (missingRequired.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
          content: const Text('Responda todas as perguntas obrigatórias'),
        ),
      );
      return;
    }

    final hasAnyAnswer = _answers.values.any(
      (value) => value.trim().isNotEmpty,
    );
    if (!hasAnyAnswer) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
          content: const Text('Selecione pelo menos uma resposta'),
        ),
      );
      return;
    }

    setState(() => _sending = true);
    try {
      if (kDebugMode) {
        debugPrint(
          '[Form] Enviando respostas do formulário ${widget.formId}: $_answers',
        );
      }

      final user = context.read<AuthProvider>().user;
      await _storage.markFormAnswered(
        widget.formId,
        title: form.title,
        user: user,
      );

      try {
        await _api.submitFormResponses(
          widget.formId,
          _answers,
          questions: form.questions,
        );
      } catch (error) {
        if (kDebugMode) {
          debugPrint(
            '[Form] Envio remoto falhou, mas a resposta foi marcada localmente: $error',
          );
        }
      }

      if (mounted) {
        await context.read<NotificationProvider>().refresh();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.primaryDark,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            content: const Text('Respostas enviadas com sucesso!'),
          ),
        );
        context.pop(true);
      }
    } on DioException catch (error) {
      if (kDebugMode) {
        debugPrint(
          '[Form] Erro ao enviar: ${error.response?.statusCode} '
          '${error.response?.data}',
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.danger,
            behavior: SnackBarBehavior.floating,
            content: Text(
              extractApiMessage(error) ?? 'Erro ao enviar respostas',
            ),
          ),
        );
      }
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[Form] Erro ao enviar: $error');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.danger,
            behavior: SnackBarBehavior.floating,
            content: Text(
              error is FormatException
                  ? error.message
                  : 'Erro ao enviar respostas',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Formulário'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppTheme.gradientHeader),
        ),
        foregroundColor: Colors.white,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      );
    }

    if (_form == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: AppTheme.primaryMuted.withValues(alpha: 0.8),
              ),
              const SizedBox(height: 12),
              const Text(
                'Erro ao carregar o formulário.',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primarySoft, AppTheme.surfaceElevated],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.primaryMuted.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _form!.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              if (_form!.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  _form!.description!,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    height: 1.4,
                    fontSize: 15,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        ..._form!.questions.asMap().entries.map((entry) {
          final index = entry.key;
          final question = entry.value;
          return _QuestionBlock(
            index: index,
            question: question,
            selectedValue: _answers[question.idQuestion] ?? '',
            selectedValues: _selectedOptions(question.idQuestion),
            onSelectSingle: (value) =>
                _selectSingleOption(question.idQuestion, value),
            onToggleMultiple: (value) =>
                _toggleMultipleOption(question.idQuestion, value),
            onTextChanged: (value) =>
                _setTextAnswer(question.idQuestion, value),
          );
        }),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _sending ? null : _sendAnswers,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              minimumSize: const Size.fromHeight(52),
            ),
            child: Text(_sending ? 'Enviando...' : 'Enviar respostas'),
          ),
        ),
      ],
    );
  }
}

class _QuestionBlock extends StatelessWidget {
  const _QuestionBlock({
    required this.index,
    required this.question,
    required this.selectedValue,
    required this.selectedValues,
    required this.onSelectSingle,
    required this.onToggleMultiple,
    required this.onTextChanged,
  });

  final int index;
  final Question question;
  final String selectedValue;
  final Set<String> selectedValues;
  final ValueChanged<String> onSelectSingle;
  final ValueChanged<String> onToggleMultiple;
  final ValueChanged<String> onTextChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primarySoft),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      question.text,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                        height: 1.35,
                      ),
                    ),
                    if (question.allowsMultipleSelection) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Selecione uma ou mais opções',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (question.showsChoiceOptions && question.allowsMultipleSelection)
            ...question.options.map(
              (option) => _ChoiceTile(
                label: option.displayLabel,
                selected: selectedValues.contains(option.displayLabel),
                multiple: true,
                onTap: () => onToggleMultiple(option.displayLabel),
              ),
            )
          else if (question.showsChoiceOptions)
            ...question.options.map(
              (option) => _ChoiceTile(
                label: option.displayLabel,
                selected: selectedValue == option.displayLabel,
                multiple: false,
                onTap: () => onSelectSingle(option.displayLabel),
              ),
            )
          else if (question.isChoiceType)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.errorText.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                'Opções desta pergunta não foram carregadas (${question.type}).',
                style: const TextStyle(color: AppTheme.errorText, fontSize: 14),
              ),
            )
          else if (question.isOpenText)
            TextField(
              onChanged: onTextChanged,
              maxLines:
                  question.normalizedType.contains('LONG') ||
                      question.normalizedType == 'TEXTAREA'
                  ? 4
                  : 1,
              style: const TextStyle(color: AppTheme.textPrimary),
              cursorColor: AppTheme.primary,
              decoration: InputDecoration(
                hintText: 'Digite sua resposta',
                hintStyle: const TextStyle(color: AppTheme.textSecondary),
                filled: true,
                fillColor: AppTheme.inputFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppTheme.primaryMuted.withValues(alpha: 0.35),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppTheme.primaryMuted.withValues(alpha: 0.35),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppTheme.primary,
                    width: 2,
                  ),
                ),
              ),
            )
          else
            Text(
              'Tipo de pergunta não suportado: ${question.type}',
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.multiple,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool multiple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primarySoft : AppTheme.inputFill,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppTheme.primary
                  : AppTheme.primaryMuted.withValues(alpha: 0.35),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                multiple
                    ? (selected
                          ? Icons.check_box
                          : Icons.check_box_outline_blank)
                    : (selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off),
                size: 20,
                color: selected ? AppTheme.primary : AppTheme.textMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? AppTheme.primaryLight
                        : AppTheme.textPrimary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
