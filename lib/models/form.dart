import 'dart:convert';

class QuestionOption {
  final String idOption;
  final String text;
  final num? numericValue;

  const QuestionOption({
    required this.idOption,
    required this.text,
    this.numericValue,
  });

  /// Valor enviado à API: texto visível; se não houver, id da opção.
  String get apiValue => answerValue;

  /// Valor preferido no envio à API (id da opção quando existir).
  String get submitValue => idOption.isNotEmpty ? idOption : answerValue;

  /// Texto visível ou id da opção.
  String get answerValue => text.isNotEmpty ? text : idOption;

  /// Rótulo para exibir na tela.
  String get displayLabel {
    if (text.isNotEmpty) return text;
    if (idOption.isNotEmpty) return idOption;
    if (numericValue != null) return numericValue.toString();
    return 'Opção';
  }

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    for (final key in ['option', 'choice', 'alternative', 'opcao']) {
      final nested = json[key];
      if (nested is Map) {
        return QuestionOption.fromJson(Map<String, dynamic>.from(nested));
      }
    }

    final id = (json['idOption'] ??
            json['id'] ??
            json['optionId'] ??
            json['key'])
        ?.toString()
        .trim();

    final rawValue = json['value'];
    final textFromFields = (json['text'] ??
            json['label'] ??
            (json['option'] is String ? json['option'] : null) ??
            (json['choice'] is String ? json['choice'] : null) ??
            json['name'] ??
            json['title'] ??
            json['description'] ??
            json['content'] ??
            json['opcao'] ??
            json['texto'] ??
            json['rotulo'] ??
            json['displayText'] ??
            json['optionText'])
        ?.toString()
        .trim();

    var text = textFromFields ?? '';
    if (text.isEmpty && rawValue != null && rawValue is! num && rawValue is! Map) {
      final valueText = rawValue.toString().trim();
      final idText = id ?? '';
      if (valueText.isNotEmpty &&
          (idText.isEmpty || valueText.toLowerCase() != idText.toLowerCase())) {
        text = valueText;
      }
    }

    final idOption = (id != null && id.isNotEmpty) ? id : text;

    return QuestionOption(
      idOption: idOption,
      text: text,
      numericValue: rawValue is num ? rawValue : null,
    );
  }
}

class Question {
  final String idQuestion;
  final String? formQuestionId;
  final String text;
  final String type;
  final bool required;
  final bool allowMultiple;
  final List<QuestionOption> options;

  const Question({
    required this.idQuestion,
    this.formQuestionId,
    required this.text,
    required this.type,
    this.required = false,
    this.allowMultiple = false,
    this.options = const [],
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final nested = json['question'];
    final source = nested is Map
        ? Map<String, dynamic>.from(nested)
        : json;

    return Question(
      idQuestion: _resolveQuestionId(json, source),
      formQuestionId: (json['idFormQuestion'] ??
              json['formQuestionId'] ??
              json['id'])
          ?.toString(),
      text: (source['text'] ??
              (source['question'] is String ? source['question'] : null) ??
              source['title'] ??
              source['label'] ??
              source['name'] ??
              source['prompt'] ??
              source['statement'] ??
              source['description'] ??
              source['pergunta'] ??
              source['enunciado'] ??
              json['text'] ??
              json['label'] ??
              json['title'])
          ?.toString() ??
          '',
      type: (source['type'] ??
              source['questionType'] ??
              source['tipo'] ??
              json['type'])
              ?.toString() ??
          'MULTIPLE_CHOICE',
      required: source['required'] as bool? ??
          source['isRequired'] as bool? ??
          json['required'] as bool? ??
          false,
      allowMultiple: source['allowMultiple'] as bool? ??
          source['multiple'] as bool? ??
          source['isMultiple'] as bool? ??
          source['multipleAnswers'] as bool? ??
          json['allowMultiple'] as bool? ??
          false,
      options: _parseOptions(_extractOptionsRaw(source, json)),
    );
  }

  static String _resolveQuestionId(
    Map<String, dynamic> json,
    Map<String, dynamic> source,
  ) {
    // Preferir código da pergunta (ex: q1_tempo_dor) — formato do portal web.
    for (final candidate in [
      source['idQuestion'],
      json['idQuestion'],
      source['code'],
      source['key'],
      json['code'],
    ]) {
      final value = candidate?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }

    for (final candidate in [
      json['idFormQuestion'],
      json['formQuestionId'],
      json['id'],
      source['id'],
    ]) {
      final value = candidate?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }

    return '';
  }

  static dynamic _extractOptionsRaw(
    Map<String, dynamic> source,
    Map<String, dynamic> json,
  ) {
    for (final key in [
      'options',
      'choices',
      'alternatives',
      'alternative',
      'questionOptions',
      'QuestionOption',
      'question_option',
      'items',
      'opcoes',
      'alternativas',
    ]) {
      final value = source[key] ?? json[key];
      if (value == null) continue;
      if (value is List && value.isNotEmpty) return value;
      if (value is Map && value.isNotEmpty) return value;
      if (value is String && value.trim().isNotEmpty) return value;
    }
    return null;
  }

  static List<QuestionOption> _parseOptions(dynamic raw) {
    if (raw == null) return [];

    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return [];
      if ((trimmed.startsWith('[') && trimmed.endsWith(']')) ||
          (trimmed.startsWith('{') && trimmed.endsWith('}'))) {
        try {
          return _parseOptions(jsonDecode(trimmed));
        } catch (_) {}
      }
      return trimmed
          .split(RegExp(r'[,;|]'))
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .map((part) => QuestionOption(idOption: part, text: part))
          .toList();
    }

    if (raw is Map) {
      return raw.entries
          .map((entry) {
            final key = entry.key.toString().trim();
            final value = entry.value;
            if (value is Map) {
              return QuestionOption.fromJson(Map<String, dynamic>.from(value));
            }
            final text = value?.toString().trim() ?? '';
            if (text.isEmpty) return null;
            return QuestionOption(idOption: key, text: text);
          })
          .whereType<QuestionOption>()
          .where((option) => option.answerValue.isNotEmpty)
          .toList();
    }

    if (raw is! List) return [];

    return raw
        .map((entry) {
          if (entry is Map<String, dynamic>) {
            if (entry['option'] is Map) {
              return QuestionOption.fromJson(
                Map<String, dynamic>.from(entry['option'] as Map),
              );
            }
            return QuestionOption.fromJson(entry);
          }
          if (entry is Map) {
            final map = Map<String, dynamic>.from(entry);
            if (map['option'] is Map) {
              return QuestionOption.fromJson(
                Map<String, dynamic>.from(map['option'] as Map),
              );
            }
            return QuestionOption.fromJson(map);
          }
          if (entry is String) {
            return QuestionOption(idOption: entry, text: entry);
          }
          return null;
        })
        .whereType<QuestionOption>()
        .where((option) => option.answerValue.isNotEmpty)
        .toList();
  }

  String get normalizedType =>
      type.toUpperCase().replaceAll(RegExp(r'[\s-]'), '_');

  bool get hasChoiceOptions => options.isNotEmpty;

  bool get allowsMultipleSelection {
    if (allowMultiple) return true;

    const multiTypes = {
      'CHECKBOX',
      'CHECK_BOX',
      'CHECKBOXES',
      'MULTIPLE_CHOICE_MULTIPLE',
      'MULTI_SELECT',
      'MULTIPLE_SELECT',
      'MULTIPLE_ANSWER',
      'MULTIPLE_CHOICES',
      'MULTI_CHOICE',
      'MULTI_CHOICE_MULTIPLE',
      'SELECT_MULTIPLE',
      'MULTIPLE_RESPONSE',
      'ESCOLHA_MULTIPLA',
      'SELECAO_MULTIPLA',
      'CAIXA_SELECAO',
    };

    return multiTypes.contains(normalizedType);
  }

  bool get isOpenText {
    const textTypes = {
      'TEXT',
      'TEXTAREA',
      'OPEN',
      'OPEN_TEXT',
      'SHORT_TEXT',
      'LONG_TEXT',
      'NUMBER',
      'NUMERIC',
    };
    return textTypes.contains(normalizedType);
  }

  bool get isChoiceType {
    if (isOpenText) return false;
    if (hasChoiceOptions) return true;

    const choiceTypes = {
      'MULTIPLE_CHOICE',
      'SINGLE_CHOICE',
      'RADIO',
      'SELECT',
      'SELECT_SINGLE',
      'CHECKBOX',
      'CHECK_BOX',
      'MULTIPLE_CHOICE_MULTIPLE',
      'MULTI_SELECT',
      'MULTIPLE_SELECT',
      'ESCOLHA_UNICA',
      'MULTIPLA_ESCOLHA',
    };

    return choiceTypes.contains(normalizedType);
  }

  bool get showsChoiceOptions => hasChoiceOptions && !isOpenText;

  QuestionOption? optionForStoredValue(String stored) {
    final normalized = stored.trim();
    if (normalized.isEmpty) return null;

    for (final option in options) {
      if (option.submitValue == normalized ||
          option.apiValue == normalized ||
          option.idOption == normalized) {
        return option;
      }
    }
    return null;
  }

  /// Id usado ao enviar resposta (join table ou id da pergunta).
  String get submitQuestionId {
    if (formQuestionId != null && formQuestionId!.isNotEmpty) {
      return formQuestionId!;
    }
    return idQuestion;
  }
}

class FormSummary {
  final String idForm;
  final String title;
  final String? description;
  final String updatedAt;

  const FormSummary({
    required this.idForm,
    required this.title,
    this.description,
    required this.updatedAt,
  });

  factory FormSummary.fromJson(Map<String, dynamic> json) {
    return FormSummary(
      idForm: (json['idForm'] ?? json['id'])?.toString() ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      updatedAt: (json['updatedAt'] ?? json['createdAt'] ?? '') as String,
    );
  }
}

class FormDetail {
  final String idForm;
  final String title;
  final String? description;
  final List<Question> questions;

  const FormDetail({
    required this.idForm,
    required this.title,
    this.description,
    this.questions = const [],
  });

  factory FormDetail.fromJson(Map<String, dynamic> json) {
    final root = _unwrapRoot(json);
    final rawQuestions = _extractQuestions(json, root);

    final questions = <Question>[];
    if (rawQuestions is List) {
      for (final entry in rawQuestions) {
        if (entry is Map<String, dynamic>) {
          questions.add(Question.fromJson(entry));
        } else if (entry is Map) {
          questions.add(Question.fromJson(Map<String, dynamic>.from(entry)));
        }
      }
    }

    return FormDetail(
      idForm: (root['idForm'] ?? root['id'] ?? json['idForm'] ?? json['id'])
              ?.toString() ??
          '',
      title: (root['title'] ?? json['title'])?.toString() ?? '',
      description: (root['description'] ?? json['description'])?.toString(),
      questions: questions,
    );
  }

  static Map<String, dynamic> _unwrapRoot(Map<String, dynamic> json) {
    var root = json;
    if (json['data'] is Map) {
      root = Map<String, dynamic>.from(json['data'] as Map);
    }
    if (root['form'] is Map) {
      root = Map<String, dynamic>.from(root['form'] as Map);
    }
    return root;
  }

  static dynamic _extractQuestions(
    Map<String, dynamic> json,
    Map<String, dynamic> root,
  ) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : null;

    for (final source in [root, data, json]) {
      if (source == null) continue;
      for (final key in [
        'questions',
        'formQuestions',
        'FormQuestions',
        'perguntas',
      ]) {
        final value = source[key];
        if (value is List && value.isNotEmpty) return value;
      }
    }

    return [];
  }
}
