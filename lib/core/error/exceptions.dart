/// Thrown by [ApiClient] on any non-2xx response or transport failure.
/// Caught exclusively inside repository implementations and converted
/// into a domain [Failure] — nothing above the Data layer ever sees this.
class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException({required this.message, this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}
