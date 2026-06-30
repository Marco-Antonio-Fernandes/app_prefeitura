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
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      date: json['date'] as String? ?? '',
    );
  }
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
      idUser: json['idUser'] as String? ?? '',
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      cpf: json['cpf'] as String?,
      active: json['active'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
      roleId: json['roleId'] as String?,
      forms: (json['forms'] as List<dynamic>?)
              ?.map((e) => UserForm.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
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
