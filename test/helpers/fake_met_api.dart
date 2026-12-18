import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:kfs_digital_museum/core/network/dio_client.dart';
import 'package:kfs_digital_museum/services/met_museum_api_service.dart';

/// Answers one request: a JSON body with a status, or a thrown error.
typedef FakeHandler = FutureOr<FakeResponse> Function(RequestOptions request);

class FakeResponse {
  const FakeResponse(this.body, {this.status = 200}) : type = null;

  /// A [DioException] of [type] instead of an answer.
  const FakeResponse.error(DioExceptionType this.type) : body = null, status = 0;

  final Object? body;
  final int status;
  final DioExceptionType? type;
}

/// A Dio adapter for automated tests only: it never touches the network.
/// Requests are routed by path to [handlers]; every request is recorded so
/// tests can check how many were made and with which parameters.
class FakeMetAdapter implements HttpClientAdapter {
  FakeMetAdapter(this.handlers);

  /// Path pattern (`/v1.1/search`, `/v1/objects/{id}` as `/v1/objects/`)
  /// to handler. The first key the request path starts with wins.
  final Map<String, FakeHandler> handlers;
  final List<RequestOptions> requests = [];

  int countOf(String pathPrefix) => requests.where((r) => r.path.startsWith(pathPrefix)).length;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final FakeHandler? handler = handlers.entries.where((e) => options.path.startsWith(e.key)).firstOrNull?.value;
    if (handler == null) return ResponseBody.fromString('{"message":"Not Found"}', 404, headers: _json);
    final FakeResponse response = await handler(options);
    if (options.cancelToken?.isCancelled ?? false) {
      throw DioException.requestCancelled(requestOptions: options, reason: 'cancelled');
    }
    if (response.type case final type?) throw DioException(requestOptions: options, type: type);
    final String body = response.body is String ? response.body! as String : jsonEncode(response.body);
    return ResponseBody.fromString(body, response.status, headers: _json);
  }

  static const Map<String, List<String>> _json = {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  };

  @override
  void close({bool force = false}) {}
}

/// A Dio client configured like the app's, answering from [adapter].
Dio fakeMetDio(FakeMetAdapter adapter) =>
    createDioClient(baseUrl: MetMuseumApiService.baseUrl)..httpClientAdapter = adapter;

/// A Met object as the real API returns it (field names verified against
/// `GET /public/collection/v1/objects/543998`).
Map<String, Object?> metObjectJson(int id, {String? title, String image = 'https://images.example/a.jpg'}) => {
  'objectID': id,
  'title': title ?? 'Object $id',
  'objectName': 'Statue',
  'objectDate': 'ca. 2528–2520 BCE',
  'period': 'Old Kingdom',
  'dynasty': 'Dynasty 4',
  'medium': 'Wood, paint',
  'dimensions': 'H. 152 cm',
  'department': 'Egyptian Art',
  'creditLine': 'Rogers Fund, 1926',
  'accessionNumber': '26.2.$id',
  'country': 'Egypt',
  'region': 'Memphite Region',
  'subregion': 'Saqqara',
  'locale': '',
  'primaryImage': image,
  'primaryImageSmall': image,
  'additionalImages': <String>[],
  'objectURL': 'https://www.metmuseum.org/art/collection/search/$id',
  'isPublicDomain': true,
};

/// A search handler serving [ids] in pages, as `/v1.1/search` does
/// (`objectIDs` is null past the last result).
FakeHandler searchServing(List<int> ids) => (request) {
  final int offset = int.parse('${request.queryParameters['offset']}');
  final int limit = int.parse('${request.queryParameters['limit']}');
  final List<int> page = ids.skip(offset).take(limit).toList();
  return FakeResponse({'total': ids.length, 'objectIDs': page.isEmpty ? null : page});
};

/// An object handler answering every ID with [metObjectJson].
FakeResponse objectServing(RequestOptions request) =>
    FakeResponse(metObjectJson(int.parse(request.path.split('/').last)));
