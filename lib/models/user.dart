class UserForm {
  final String id;
  final String title;
  final String date;

  const UserForm({
    required this.id,
    required this.title,
    required this.date,
  });

  factory UserForm.fromJson(Map<String, dynamic> json) {
    return UserForm(
      id: _asString(json['id']),
      title: _asString(json['title']),
      date: _asString(json['date']),
    );
  }

  static String _asString(dynamic value) => value?.toString() ?? '';
}

class User {
  final String idUser;
  final String email;
  final String name;
  final String? cpf;
  final bool active;
  final String createdAt;
  final String updatedAt;
  final String? roleId;
  final List<UserForm> forms;

  const User({
    required this.idUser,
    required this.email,
    required this.name,
    this.cpf,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
    this.roleId,
    this.forms = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      idUser: UserForm._asString(json['idUser'] ?? json['id']),
      email: UserForm._asString(json['email']),
      name: UserForm._asString(json['name']),
      cpf: json['cpf']?.toString(),
      active: json['active'] as bool? ?? false,
      createdAt: UserForm._asString(json['createdAt']),
      updatedAt: UserForm._asString(json['updatedAt']),
      roleId: json['roleId']?.toString(),
      forms: _parseForms(json['forms']),
    );
  }

  static List<UserForm> _parseForms(dynamic raw) {
    if (raw is! List) return [];

    return raw
        .map((entry) {
          if (entry is Map<String, dynamic>) {
            return UserForm.fromJson(entry);
          }
          if (entry is Map) {
            return UserForm.fromJson(Map<String, dynamic>.from(entry));
          }
          return null;
        })
        .whereType<UserForm>()
        .toList();
  }

  Map<String, dynamic> toJson() => {
        'idUser': idUser,
        'email': email,
        'name': name,
        'cpf': cpf,
        'active': active,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'roleId': roleId,
        'forms': forms
            .map((f) => {'id': f.id, 'title': f.title, 'date': f.date})
            .toList(),
      };
}
