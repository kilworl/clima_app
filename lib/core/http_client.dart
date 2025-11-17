import 'dart:convert';
import 'package:http/http.dart' as http;

import 'exceptions.dart';

class HttpClient {
  final http.Client _inner;

  HttpClient({http.Client? inner}) : _inner = inner ?? http.Client();

  Future<Map<String, dynamic>> getJson(Uri uri) async {
    final sanitized = uri.replace(queryParameters: {
      ...uri.queryParameters,
      'key': '***',
    });
    print('HTTP GET ' + sanitized.toString());
    final response = await _inner.get(uri);
    print('HTTP ' + response.statusCode.toString() + ' for ' + sanitized.toString());

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body) as Map<String, dynamic>;
    }

    throw HttpRequestException(
      statusCode: response.statusCode,
      body: response.body,
    );
  }

  void close() => _inner.close();
}
