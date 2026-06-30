class QuestionOption {
  final String idOption;
  final String text;
  final num? value;

  const QuestionOption({
    required this.idOption,
    required this.text,
    this.value,
  });

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    return QuestionOption(
      idOption: json['idOption'] as String? ?? '',
      text: json['text'] as String? ?? '',
      value: json['value'] as num?,
    );
  }
}

class Question {
  final String idQuestion;
  final String text;
  final String type;
  final bool required;
  final List<QuestionOption> options;

  const Question({
    required this.idQuestion,
    required this.text,
    required this.type,
    this.required = false,
    this.options = const [],
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      idQuestion: json['idQuestion'] as String? ?? '',
      text: json['text'] as String? ?? '',
      type: json['type'] as String? ?? 'MULTIPLE_CHOICE',
      required: json['required'] as bool? ?? false,
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => QuestionOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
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
      idForm: json['idForm'] as String? ?? '',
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
    return FormDetail(
      idForm: json['idForm'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      questions: (json['questions'] as List<dynamic>?)
              ?.map((e) => Question.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
