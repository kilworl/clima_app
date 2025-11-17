class HttpRequestException implements Exception {
  final int statusCode;
  final String body;

  HttpRequestException({required this.statusCode, required this.body});

  @override
  String toString() =>
      'HttpRequestException(statusCode: $statusCode, body: $body)';
}

class CacheException implements Exception {
  final String message;

  CacheException(this.message);

  @override
  String toString() => 'CacheException($message)';
}
