import 'package:flutter/foundation.dart';

class Env {
  static const productionApiUrl = 'https://semdor.paranavai.pr.gov.br/back';
  static const webDevProxyUrl = 'http://127.0.0.1:8765';

  /// Em web dev usa proxy local (tools/cors_proxy.dart) por causa de CORS.
  /// Mobile/desktop fala direto com a API.
  static String get apiUrl {
    const fromDefine = String.fromEnvironment('API_URL');
    if (fromDefine.isNotEmpty) return fromDefine;
    if (kIsWeb) return webDevProxyUrl;
    return productionApiUrl;
  }
}
