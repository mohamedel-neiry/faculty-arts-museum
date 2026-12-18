import 'package:dio/dio.dart';

/// Builds the app's [Dio] HTTP client for one external API.
///
/// Every service gets its own client with the same conservative defaults: a
/// short connection timeout (a visitor without internet sees an error quickly
/// instead of a frozen page), a longer receive timeout for slow networks, and
/// JSON in both directions.
Dio createDioClient({
  required String baseUrl,
  Duration connectTimeout = const Duration(seconds: 10),
  Duration receiveTimeout = const Duration(seconds: 20),
}) {
  return Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      responseType: ResponseType.json,
      headers: const {'Accept': 'application/json'},
    ),
  );
}
