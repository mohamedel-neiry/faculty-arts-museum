import 'package:dio/dio.dart';

import '../core/network/api_failure.dart';
import '../models/met_artwork.dart';
import '../models/met_search_result.dart';

/// The Metropolitan Museum of Art Collection API (public, no key, no
/// billing): https://metmuseum.github.io/
///
/// Endpoints used (both GET):
/// * `/v1.1/search` — paginated search (`offset`, `limit`), returning
///   matching object IDs. It replaced `/v1/search`, retired on 2026-10-01.
/// * `/v1/objects/{objectID}` — one object's details.
///
/// Every [DioException] and malformed response is rethrown as an
/// [ApiFailure], so callers never handle Dio types.
class MetMuseumApiService {
  MetMuseumApiService(this._dio);

  static const String baseUrl = 'https://collectionapi.metmuseum.org/public/collection';

  /// The Met's "Egyptian Art" department (`GET /v1/departments`).
  static const int egyptianArtDepartmentId = 10;

  final Dio _dio;

  /// One page of Egyptian Art objects that have photographs, matching
  /// [query] (all of them when [query] is empty).
  Future<MetSearchResult> searchEgyptianArt({
    required String query,
    required int offset,
    required int limit,
    CancelToken? cancelToken,
  }) {
    return _get(
      '/v1.1/search',
      queryParameters: {
        'departmentId': egyptianArtDepartmentId,
        'hasImages': true,
        if (query.isNotEmpty) 'q': query,
        'offset': offset,
        'limit': limit,
      },
      cancelToken: cancelToken,
      parse: MetSearchResult.fromJson,
    );
  }

  /// The object with the given [id].
  Future<MetArtwork> fetchObject(int id, {CancelToken? cancelToken}) =>
      _get('/v1/objects/$id', cancelToken: cancelToken, parse: MetArtwork.fromJson);

  Future<T> _get<T>(
    String path, {
    Map<String, Object>? queryParameters,
    CancelToken? cancelToken,
    required T Function(Map<String, dynamic> json) parse,
  }) async {
    try {
      final Response<Object?> response = await _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
      final Object? body = response.data;
      if (body is! Map<String, dynamic>) throw const FormatException('Expected a JSON object');
      return parse(body);
    } on DioException catch (error) {
      throw ApiFailure.fromDioException(error);
    } on FormatException {
      throw const ApiFailure(ApiFailureKind.invalidData);
    }
  }
}
