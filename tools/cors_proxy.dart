import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_proxy/shelf_proxy.dart';

/// Proxy CORS para desenvolvimento web.
/// Rode: dart run tools/cors_proxy.dart
/// Depois: flutter run -d edge
const _target = 'https://semdor.paranavai.pr.gov.br/back';
const _port = 8765;

const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
  'Access-Control-Allow-Headers':
      'Origin, Content-Type, Accept, Authorization, X-Requested-With',
};

Middleware corsMiddleware() {
  return (Handler inner) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _corsHeaders);
      }

      final response = await inner(request);
      return response.change(
        headers: {...response.headers, ..._corsHeaders},
      );
    };
  };
}

Future<void> main() async {
  final handler = Pipeline()
      .addMiddleware(corsMiddleware())
      .addHandler(proxyHandler(_target));

  final server = await serve(handler, InternetAddress.loopbackIPv4, _port);
  // ignore: avoid_print
  print('Proxy CORS ativo: http://${server.address.host}:${server.port}');
  // ignore: avoid_print
  print('Encaminhando para $_target');
  // ignore: avoid_print
  print('Em outro terminal: flutter run -d edge');
}
