import 'package:dio/dio.dart';

/// Why a request to an external API failed, in terms the interface can
/// explain to a visitor.
enum ApiFailureKind {
  /// The device could not reach the server (offline, DNS, blocked).
  noConnection,

  /// The connection was not established in time.
  connectionTimeout,

  /// The server accepted the connection but did not finish answering in time.
  receiveTimeout,

  /// The server answered with an error status (4xx or 5xx).
  server,

  /// The server answered, but not with the data the app expects.
  invalidData,

  /// The request was cancelled by the app (a newer search replaced it).
  cancelled,

  /// Anything else.
  unexpected,
}

/// A failed external API request. Services throw this instead of
/// [DioException], so providers and widgets never depend on Dio.
class ApiFailure implements Exception {
  const ApiFailure(this.kind, {this.statusCode});

  /// Classifies a [DioException] by its [DioException.type].
  factory ApiFailure.fromDioException(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout || DioExceptionType.sendTimeout =>
      const ApiFailure(ApiFailureKind.connectionTimeout),
    DioExceptionType.receiveTimeout || DioExceptionType.transformTimeout =>
      const ApiFailure(ApiFailureKind.receiveTimeout),
    DioExceptionType.badResponse => ApiFailure(ApiFailureKind.server, statusCode: error.response?.statusCode),
    DioExceptionType.connectionError => const ApiFailure(ApiFailureKind.noConnection),
    DioExceptionType.cancel => const ApiFailure(ApiFailureKind.cancelled),
    DioExceptionType.badCertificate || DioExceptionType.unknown => const ApiFailure(ApiFailureKind.unexpected),
  };

  final ApiFailureKind kind;

  /// The HTTP status of a [ApiFailureKind.server] failure, when known.
  final int? statusCode;

  bool get isNotFound => kind == ApiFailureKind.server && statusCode == 404;

  @override
  String toString() => 'ApiFailure(${kind.name}${statusCode == null ? '' : ', HTTP $statusCode'})';
}
