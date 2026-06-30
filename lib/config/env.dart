class Env {
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://prefeitura.back.renannardi.com',
  );

  /// Modo dev: entra direto sem backend. Desligar quando API voltar.
  static const skipAuth = true;
}
