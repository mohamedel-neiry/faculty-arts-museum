import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/core/network/api_failure.dart';
import 'package:kfs_digital_museum/models/met_artwork.dart';
import 'package:kfs_digital_museum/models/met_search_result.dart';
import 'package:kfs_digital_museum/services/met_museum_api_service.dart';

import '../helpers/fake_met_api.dart';

/// Uses a local fake adapter (no network). The real API is checked in the
/// browser, not here.
void main() {
  group('ApiFailure.fromDioException', () {
    final RequestOptions options = RequestOptions(path: '/v1/objects/1');

    ApiFailureKind kindOf(DioExceptionType type, {int? status}) => ApiFailure.fromDioException(
      DioException(
        requestOptions: options,
        type: type,
        response: status == null ? null : Response<Object?>(requestOptions: options, statusCode: status),
      ),
    ).kind;

    test('maps every DioException type to what the visitor is told', () {
      expect(kindOf(DioExceptionType.connectionError), ApiFailureKind.noConnection);
      expect(kindOf(DioExceptionType.connectionTimeout), ApiFailureKind.connectionTimeout);
      expect(kindOf(DioExceptionType.sendTimeout), ApiFailureKind.connectionTimeout);
      expect(kindOf(DioExceptionType.receiveTimeout), ApiFailureKind.receiveTimeout);
      expect(kindOf(DioExceptionType.badResponse, status: 503), ApiFailureKind.server);
      expect(kindOf(DioExceptionType.cancel), ApiFailureKind.cancelled);
      expect(kindOf(DioExceptionType.unknown), ApiFailureKind.unexpected);
      expect(kindOf(DioExceptionType.badCertificate), ApiFailureKind.unexpected);
    });

    test('keeps the HTTP status of a server error', () {
      final ApiFailure failure = ApiFailure.fromDioException(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response<Object?>(requestOptions: options, statusCode: 404),
        ),
      );
      expect(failure.statusCode, 404);
      expect(failure.isNotFound, isTrue);
    });
  });

  group('MetMuseumApiService', () {
    test('searches the Egyptian Art department with photographs, paginated', () async {
      final FakeMetAdapter adapter = FakeMetAdapter({
        '/v1.1/search': (request) => const FakeResponse({'total': 1146, 'objectIDs': [543998, 556794]}),
      });
      final MetSearchResult result = await MetMuseumApiService(fakeMetDio(adapter)).searchEgyptianArt(
        query: 'statue',
        offset: 24,
        limit: 12,
      );
      expect(result.objectIds, [543998, 556794]);
      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.uri.toString(), startsWith('https://collectionapi.metmuseum.org/public/collection/v1.1/search'));
      expect(request.queryParameters, {
        'departmentId': 10,
        'hasImages': true,
        'q': 'statue',
        'offset': 24,
        'limit': 12,
      });
    });

    test('an empty search sends no q parameter', () async {
      final FakeMetAdapter adapter = FakeMetAdapter({
        '/v1.1/search': (request) => const FakeResponse({'total': 0, 'objectIDs': null}),
      });
      await MetMuseumApiService(fakeMetDio(adapter)).searchEgyptianArt(query: '', offset: 0, limit: 12);
      expect(adapter.requests.single.queryParameters.containsKey('q'), isFalse);
    });

    test('fetches and parses one object', () async {
      final FakeMetAdapter adapter = FakeMetAdapter({'/v1/objects/': objectServing});
      final MetArtwork artwork = await MetMuseumApiService(fakeMetDio(adapter)).fetchObject(543998);
      expect(artwork.id, 543998);
      expect(adapter.requests.single.path, '/v1/objects/543998');
    });

    Future<ApiFailure> failureOf(FakeResponse response) async {
      final FakeMetAdapter adapter = FakeMetAdapter({'/v1/objects/': (request) => response});
      try {
        await MetMuseumApiService(fakeMetDio(adapter)).fetchObject(1);
      } on ApiFailure catch (failure) {
        return failure;
      }
      fail('expected an ApiFailure');
    }

    test('turns transport and server errors into ApiFailure', () async {
      expect((await failureOf(const FakeResponse.error(DioExceptionType.connectionError))).kind, ApiFailureKind.noConnection);
      expect((await failureOf(const FakeResponse.error(DioExceptionType.receiveTimeout))).kind, ApiFailureKind.receiveTimeout);
      final ApiFailure server = await failureOf(const FakeResponse({'message': 'boom'}, status: 500));
      expect(server.kind, ApiFailureKind.server);
      expect(server.statusCode, 500);
      expect((await failureOf(const FakeResponse({'message': 'ObjectID not found'}, status: 404))).isNotFound, isTrue);
    });

    test('a body that is not the expected JSON is invalid data', () async {
      expect((await failureOf(const FakeResponse('[1, 2, 3]'))).kind, ApiFailureKind.invalidData);
      expect((await failureOf(const FakeResponse({'title': 'no objectID'}))).kind, ApiFailureKind.invalidData);
    });
  });
}
