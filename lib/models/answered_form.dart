class AnsweredFormRecord {
  final String formId;
  final String title;
  final DateTime answeredAt;

  const AnsweredFormRecord({
    required this.formId,
    required this.title,
    required this.answeredAt,
  });

  Map<String, dynamic> toJson() => {
        'formId': formId,
        'title': title,
        'answeredAt': answeredAt.toIso8601String(),
      };

  factory AnsweredFormRecord.fromJson(Map<String, dynamic> json) {
    return AnsweredFormRecord(
      formId: json['formId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      answeredAt: DateTime.tryParse(json['answeredAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
