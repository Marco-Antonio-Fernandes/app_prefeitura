enum NotificationType { formPending, formReminder, accountApproved }

class AppNotification {
  final String id;
  final String formId;
  final String title;
  final String message;
  final DateTime createdAt;
  final NotificationType type;
  final bool read;

  const AppNotification({
    required this.id,
    required this.formId,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.type,
    this.read = false,
  });

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        formId: formId,
        title: title,
        message: message,
        createdAt: createdAt,
        type: type,
        read: read ?? this.read,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'formId': formId,
        'title': title,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'type': type.name,
        'read': read,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String? ?? '',
      formId: json['formId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      type: NotificationType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => NotificationType.formPending,
      ),
      read: json['read'] as bool? ?? false,
    );
  }
}
